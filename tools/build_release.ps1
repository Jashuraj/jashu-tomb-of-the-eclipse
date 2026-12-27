# Reproducible, portable release build & verification script (no signing secrets in Git).
# Supports -GodotExe / $env:GODOT_EXE / PATH discovery, clean-clone preset materialization,
# Android SDK / aapt2 / apksigner discovery, Web/Windows ZIP packaging, secret/leak scanning,
# SHA256SUMS.txt, and release-manifest.json.
param(
    [string]$GodotExe = "",
    [string]$Version = "0.0.1",
    [string]$OutDir = "release_out",
    [switch]$ExportWeb = $true,
    [switch]$WebOptimizeAudio,
    [int64]$MaxWebPckBytes = 99614720,
    [switch]$ExportWindows,
    [switch]$ExportAndroidRelease,
    [switch]$RegeneratePresets
)
$ErrorActionPreference = "Stop"

function Resolve-GodotExe([string]$Explicit) {
    if (-not [string]::IsNullOrWhiteSpace($Explicit)) {
        if (-not (Test-Path $Explicit)) { throw "Explicit -GodotExe not found: $Explicit" }
        return (Resolve-Path $Explicit).Path
    }
    if (-not [string]::IsNullOrWhiteSpace($env:GODOT_EXE) -and (Test-Path $env:GODOT_EXE)) {
        return (Resolve-Path $env:GODOT_EXE).Path
    }
    foreach ($name in "godot4", "godot", "Godot_v4.7.2-stable_win64_console") {
        $cmd = Get-Command $name -ErrorAction SilentlyContinue
        if ($cmd) { return $cmd.Source }
    }
    $fallback = "D:\tools\godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe"
    if (Test-Path $fallback) { return $fallback }
    throw "Godot executable not found. Pass -GodotExe or set GODOT_EXE or add godot to PATH."
}

function Resolve-AndroidTool([string]$ToolName) {
    $cmd = Get-Command $ToolName -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $roots = @($env:ANDROID_SDK_ROOT, $env:ANDROID_HOME, (Join-Path $env:LOCALAPPDATA "Android\Sdk")) | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }
    foreach ($r in $roots) {
        $bt = Join-Path $r "build-tools"
        if (Test-Path $bt) {
            $versions = Get-ChildItem $bt -Directory | Sort-Object Name -Descending
            foreach ($v in $versions) {
                foreach ($ext in ".exe", ".bat", "") {
                    $cand = Join-Path $v.FullName ($ToolName + $ext)
                    if (Test-Path $cand) { return $cand }
                }
            }
        }
    }
    return ""
}

function Resolve-FfmpegExe {
    $cmd = Get-Command ffmpeg -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $wg = Get-ChildItem (Join-Path $env:LOCALAPPDATA "Microsoft\WinGet\Packages") -Filter "ffmpeg.exe" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($wg) { return $wg.FullName }
    return ""
}

function Test-NoSecretLeaks([string[]]$ScanFiles, [string[]]$Patterns) {
    foreach ($f in $ScanFiles) {
        if (-not (Test-Path $f)) { continue }
        $bytes = (Get-Item $f).Length
        if ($bytes -eq 0) { continue }
        foreach ($pat in $Patterns) {
            if (Select-String -Path $f -Pattern $pat -Quiet -ErrorAction SilentlyContinue) {
                throw "Security/leak scan FAILED: pattern '$pat' matched inside '$f'"
            }
        }
    }
}

$GodotExe = Resolve-GodotExe $GodotExe
$godotVer = (& $GodotExe --version | Select-Object -First 1).Trim()
$sourceCommit = (git rev-parse HEAD).Trim()
$sourceBranch = (git branch --show-current).Trim()
$allowlist = Get-Content "release/allowlist.json" -Raw | ConvertFrom-Json

Write-Output "=== PREFLIGHT ==="
Write-Output "Godot: $godotVer ($GodotExe)"
Write-Output "Branch/HEAD: $sourceBranch @ $sourceCommit"

# 1. Verify non-negotiable protections (never reads data/levels/s1_l02.json!).
if (-not (Test-Path "assets/sprites/player/jashu_sheet.png")) { throw "Missing jashu_sheet.png" }
$atlasSha = (Get-FileHash -Algorithm SHA256 "assets/sprites/player/jashu_sheet.png").Hash
if ($atlasSha -ne $allowlist.required_jashu_atlas_sha256) { throw "jashu_sheet.png hash mismatch: $atlasSha" }
if (Test-Path "assets/audio/generated_s1") { throw "T-034 generated_s1 directory must stay absent" }

$relCfg = Get-Content "data/legal/release_config.json" -Raw | ConvertFrom-Json
$releaseStatus = [string]$relCfg.release_status

# 2. Clean-clone preset materialization from tracked template.
if ($RegeneratePresets -or -not (Test-Path "export_presets.cfg")) {
    if (-not (Test-Path "export_presets.template.cfg")) { throw "Missing export_presets.template.cfg" }
    Copy-Item "export_presets.template.cfg" "export_presets.cfg" -Force
    Write-Output "Materialized export_presets.cfg from export_presets.template.cfg"
}
$cfg = Get-Content "export_presets.cfg" -Raw
if ($cfg -notmatch "permissions/internet=true") { throw "Android permissions/internet=true missing in export_presets.cfg" }
if ($cfg -match "permissions/internet=false") { throw "Found permissions/internet=false in export_presets.cfg" }
if (([regex]::Matches($cfg, "backend/\*")).Count -lt 3) { throw "backend/* must be excluded in all 3 presets" }
if (([regex]::Matches($cfg, "web/\*")).Count -lt 3) { Write-Warning "web/* exclusion recommended on all 3 presets" }

# 3. Client source secret scan.
$clientSources = @(Get-ChildItem "autoloads","ui","ui/components","data/legal" -Include *.gd,*.json -File -Recurse).FullName
Test-NoSecretLeaks -ScanFiles $clientSources -Patterns @($allowlist.forbidden_patterns)

New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
$manifestAssets = @()
$platformStatuses = [ordered]@{}

# 4. Web Release Export + complete offline ZIP
if ($ExportWeb) {
    Write-Output "=== EXPORTING WEB ==="
    New-Item -ItemType Directory -Path "exports/web" -Force | Out-Null
    $sha7 = (git rev-parse --short=7 HEAD).Trim()
    $musicBackupDir = ""
    $musicBackups = @()
    try {
        if ($WebOptimizeAudio) {
            $ffmpegExe = Resolve-FfmpegExe
            if ([string]::IsNullOrWhiteSpace($ffmpegExe)) {
                throw "ffmpeg not found; required for -WebOptimizeAudio."
            }
            $musicBackupDir = Join-Path ([System.IO.Path]::GetTempPath()) ("jashu_web_music_" + [guid]::NewGuid().ToString("N"))
            New-Item -ItemType Directory -Path (Join-Path $musicBackupDir "ogg") -Force | Out-Null
            New-Item -ItemType Directory -Path (Join-Path $musicBackupDir "imported") -Force | Out-Null
            $targets = Get-ChildItem "assets/audio/music" -Filter "*.ogg" -File | Where-Object { $_.Length -gt 500000 }
            Write-Output "Web audio optimization: transcoding $($targets.Count) music tracks with ffmpeg (40k stereo 32kHz Vorbis)..."
            foreach ($t in $targets) {
                $bakOgg = Join-Path $musicBackupDir ("ogg\" + $t.Name)
                Copy-Item $t.FullName $bakOgg -Force
                $origHash = (Get-FileHash -Algorithm SHA256 $t.FullName).Hash
                $impFiles = @(Get-ChildItem ".godot/imported" -Filter ($t.Name + "-*") -File -ErrorAction SilentlyContinue)
                $impBaks = @()
                foreach ($im in $impFiles) {
                    $bakImp = Join-Path $musicBackupDir ("imported\" + $im.Name)
                    Copy-Item $im.FullName $bakImp -Force
                    $impBaks += @{ Src = $im.FullName; Bak = $bakImp }
                }
                $sideImp = $t.FullName + ".import"
                if (Test-Path $sideImp) {
                    $bakSide = Join-Path $musicBackupDir ("ogg\" + $t.Name + ".import")
                    Copy-Item $sideImp $bakSide -Force
                    $impBaks += @{ Src = $sideImp; Bak = $bakSide }
                }
                $musicBackups += @{ Src = $t.FullName; Bak = $bakOgg; Hash = $origHash; Imported = $impBaks }
                $tmpOut = Join-Path $musicBackupDir ("enc_" + $t.Name)
                & $ffmpegExe -y -loglevel error -i $bakOgg -vn -c:a libvorbis -b:a 40k -ac 2 -ar 32000 $tmpOut
                if ($LASTEXITCODE -ne 0 -or -not (Test-Path $tmpOut)) {
                    throw "ffmpeg failed for $($t.Name) (exit $LASTEXITCODE)"
                }
                Copy-Item $tmpOut $t.FullName -Force
            }
            & $GodotExe --headless --path . --import
            if ($LASTEXITCODE -ne 0) { throw "Godot import failed after Web audio optimization ($LASTEXITCODE)" }
        }

        & $GodotExe --headless --path . --export-release "Web" "exports/web/index.html"
        if ($LASTEXITCODE -ne 0) { throw "Web export failed (exit $LASTEXITCODE)" }
    } finally {
        if ($musicBackups.Count -gt 0) {
            Write-Output "Restoring original full-bitrate music tracks and import cache..."
            foreach ($b in $musicBackups) {
                Copy-Item $b.Bak $b.Src -Force
                $restoredHash = (Get-FileHash -Algorithm SHA256 $b.Src).Hash
                if ($restoredHash -ne $b.Hash) {
                    throw "CRITICAL: failed restoring original SHA256 for $($b.Src)"
                }
                foreach ($ib in $b.Imported) {
                    Copy-Item $ib.Bak $ib.Src -Force
                }
            }
        }
        if (-not [string]::IsNullOrWhiteSpace($musicBackupDir) -and (Test-Path $musicBackupDir)) {
            Remove-Item $musicBackupDir -Recurse -Force
        }
    }

    $webHtml = [System.IO.File]::ReadAllText((Resolve-Path "exports/web/index.html").Path, [System.Text.UTF8Encoding]::new($false))
    $buildStamp = "v$Version-preview - $sha7"
    if ($webHtml -match "__BUILD_STAMP__") {
        $webHtml = $webHtml.Replace("__BUILD_STAMP__", $buildStamp)
        [System.IO.File]::WriteAllText((Resolve-Path "exports/web/index.html").Path, $webHtml, [System.Text.UTF8Encoding]::new($false))
    }
    if ($webHtml -notmatch "AWAKENING THE ECLIPSE" -or $webHtml -notmatch "data:image/webp;base64,") {
        throw "Custom Egyptian Web shell missing from exports/web/index.html!"
    }
    if ($webHtml -notmatch "fullscreen-btn" -or $webHtml -notmatch "Complete Season 1 to unlock") {
        throw "Fullscreen toggle or First Adventure teaser missing from exports/web/index.html!"
    }
    if ($webHtml -match "__BUILD_STAMP__") { throw "Unreplaced __BUILD_STAMP__ placeholder in index.html!" }
    if ($webHtml -match "#242424") { throw "Default Godot grey loading screen leaked into exports/web/index.html!" }
    if (([regex]::Matches($webHtml, '\$GODOT_[A-Z_]+')).Count -gt 0) { throw "Unreplaced GODOT template placeholder in index.html!" }

    $pckBytesCheck = (Get-Item "exports/web/index.pck").Length
    if ($WebOptimizeAudio -and $pckBytesCheck -gt $MaxWebPckBytes) {
        throw "Web index.pck exceeds limit: $pckBytesCheck B > $MaxWebPckBytes B"
    }

    foreach ($req in $allowlist.required_pck_entries) {
        if (-not (Select-String -Path "exports/web/index.pck" -Pattern ([regex]::Escape($req)) -Quiet)) {
            throw "Required entry '$req' missing from exports/web/index.pck!"
        }
    }
    Test-NoSecretLeaks -ScanFiles @("exports/web/index.html","exports/web/index.js","exports/web/index.pck") -Patterns @($allowlist.forbidden_patterns)

    $webStage = Join-Path $OutDir "_stage_web"
    if (Test-Path $webStage) { Remove-Item $webStage -Recurse -Force }
    New-Item -ItemType Directory -Path $webStage -Force | Out-Null
    foreach ($fn in $allowlist.platforms.web.allowed_files) {
        $src = Join-Path "exports/web" $fn
        if (Test-Path $src) { Copy-Item $src (Join-Path $webStage $fn) -Force }
    }
    foreach ($fn in $allowlist.platforms.web.required_files) {
        if (-not (Test-Path (Join-Path $webStage $fn))) { throw "Missing required Web artifact: $fn" }
    }
    $webZip = Join-Path $OutDir ("JashuTombOfTheEclipse-v" + $Version + "-web.zip")
    if (Test-Path $webZip) { Remove-Item $webZip -Force }
    Compress-Archive -Path (Join-Path $webStage "*") -DestinationPath $webZip -CompressionLevel Optimal
    Remove-Item $webStage -Recurse -Force

    $webZipItem = Get-Item $webZip
    $webSha = (Get-FileHash -Algorithm SHA256 $webZip).Hash
    $pckBytes = (Get-Item "exports/web/index.pck").Length
    $wasmBytes = (Get-Item "exports/web/index.wasm").Length
    $htmlBytes = (Get-Item "exports/web/index.html").Length
    Write-Output "Web HTML: $htmlBytes B | PCK: $pckBytes B | WASM: $wasmBytes B | ZIP: $($webZipItem.Length) B | SHA256: $webSha"
    $manifestAssets += [ordered]@{
        platform = "web"; file = $webZipItem.Name; bytes = $webZipItem.Length; sha256 = $webSha;
        pck_bytes = $pckBytes; wasm_bytes = $wasmBytes; html_bytes = $htmlBytes; signed = $null; validated = "EXPORT_AND_STATIC_SCAN_ONLY"
    }
    $platformStatuses["web"] = "BUILT_PENDING_BROWSER_QA"
}

# 5. Windows x64 Release Export + complete ZIP
if ($ExportWindows) {
    Write-Output "=== EXPORTING WINDOWS X64 ==="
    New-Item -ItemType Directory -Path "exports/windows" -Force | Out-Null
    & $GodotExe --headless --path . --export-release "Windows Desktop" "exports/windows/JashuTombOfTheEclipse.exe"
    if ($LASTEXITCODE -ne 0) { throw "Windows export failed (exit $LASTEXITCODE)" }
    $exePath = "exports/windows/JashuTombOfTheEclipse.exe"
    $pckPath = "exports/windows/JashuTombOfTheEclipse.pck"
    if (-not (Test-Path $exePath) -or -not (Test-Path $pckPath)) { throw "Windows EXE or PCK missing!" }
    foreach ($req in $allowlist.required_pck_entries) {
        if (-not (Select-String -Path $pckPath -Pattern ([regex]::Escape($req)) -Quiet)) {
            throw "Required entry '$req' missing from Windows PCK!"
        }
    }
    Test-NoSecretLeaks -ScanFiles @($pckPath) -Patterns @($allowlist.forbidden_patterns)
    $sig = Get-AuthenticodeSignature $exePath
    $isSigned = ($sig.Status -eq "Valid")
    Write-Output "Windows Authenticode status: $($sig.Status)"

    $winStage = Join-Path $OutDir "_stage_win"
    if (Test-Path $winStage) { Remove-Item $winStage -Recurse -Force }
    New-Item -ItemType Directory -Path $winStage -Force | Out-Null
    Copy-Item $exePath, $pckPath $winStage -Force
    Get-ChildItem "exports/windows" -Filter "*.dll" -File | ForEach-Object { Copy-Item $_.FullName $winStage -Force }
    $readmeWin = @"
JASHU: TOMB OF THE ECLIPSE - Season 1: The Second Crown (Windows x64)
Version: $Version | Source commit: $sourceCommit | Build status: $releaseStatus

Install & Run:
1. Extract ALL files from this ZIP into a single folder.
2. Keep JashuTombOfTheEclipse.exe and JashuTombOfTheEclipse.pck together.
3. Run JashuTombOfTheEclipse.exe.
Note: Unsigned builds trigger Windows SmartScreen ("More info" -> "Run anyway").
Authenticode status: $($sig.Status)
"@
    Set-Content -Path (Join-Path $winStage "README_INSTALL.txt") -Value $readmeWin -Encoding UTF8
    $winZip = Join-Path $OutDir ("JashuTombOfTheEclipse-v" + $Version + "-win64.zip")
    if (Test-Path $winZip) { Remove-Item $winZip -Force }
    Compress-Archive -Path (Join-Path $winStage "*") -DestinationPath $winZip -CompressionLevel Optimal
    Remove-Item $winStage -Recurse -Force

    $winZipItem = Get-Item $winZip
    $winSha = (Get-FileHash -Algorithm SHA256 $winZip).Hash
    Write-Output "Windows ZIP: $($winZipItem.Length) B | SHA256: $winSha | Signed: $isSigned"
    $manifestAssets += [ordered]@{
        platform = "windows"; file = $winZipItem.Name; bytes = $winZipItem.Length; sha256 = $winSha;
        exe_bytes = (Get-Item $exePath).Length; pck_bytes = (Get-Item $pckPath).Length;
        signed = $isSigned; authenticode_status = [string]$sig.Status; validated = "EXPORT_AND_STATIC_SCAN_ONLY"
    }
    $platformStatuses["windows"] = "BUILT_PENDING_CLEAN_MACHINE_TEST"
}

# 6. Android Signed Release APK ONLY (refuses --export-debug!)
if ($ExportAndroidRelease) {
    Write-Output "=== EXPORTING ANDROID RELEASE APK ==="
    $ksPath = $env:ANDROID_KEYSTORE_PATH
    $ksUser = $env:ANDROID_KEYSTORE_USER
    $ksPass = $env:ANDROID_KEYSTORE_PASS
    if ([string]::IsNullOrWhiteSpace($ksPath) -or [string]::IsNullOrWhiteSpace($ksUser) -or [string]::IsNullOrWhiteSpace($ksPass) -or -not (Test-Path $ksPath)) {
        throw "Android release export BLOCKED: set ANDROID_KEYSTORE_PATH, ANDROID_KEYSTORE_USER, and ANDROID_KEYSTORE_PASS to your real release keystore. Debug APK is forbidden for public releases."
    }
    $aapt2 = Resolve-AndroidTool "aapt2"
    $apksigner = Resolve-AndroidTool "apksigner"
    if ([string]::IsNullOrWhiteSpace($aapt2) -or [string]::IsNullOrWhiteSpace($apksigner)) {
        throw "Android validators missing (aapt2='$aapt2', apksigner='$apksigner'). Set ANDROID_SDK_ROOT or ANDROID_HOME."
    }
    $env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH = $ksPath
    $env:GODOT_ANDROID_KEYSTORE_RELEASE_USER = $ksUser
    $env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD = $ksPass
    New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
    $apkOut = Join-Path $OutDir ("JashuTombOfTheEclipse-v" + $Version + "-arm64.apk")
    & $GodotExe --headless --path . --export-release "Android" $apkOut
    if ($LASTEXITCODE -ne 0) { throw "Android release export failed (exit $LASTEXITCODE)" }

    $perms = (& $aapt2 dump permissions $apkOut) -join "`n"
    if ($perms -notmatch "android\.permission\.INTERNET") { throw "INTERNET permission missing from release APK!" }
    & $apksigner verify --verbose $apkOut
    if ($LASTEXITCODE -ne 0) { throw "apksigner verification failed!" }
    $apkItem = Get-Item $apkOut
    $apkSha = (Get-FileHash -Algorithm SHA256 $apkOut).Hash
    Write-Output "Android Release APK: $($apkItem.Length) B | SHA256: $apkSha"
    $manifestAssets += [ordered]@{
        platform = "android"; file = $apkItem.Name; bytes = $apkItem.Length; sha256 = $apkSha;
        signed = $true; validated = "SIGNED_STATIC_VERIFIED_PENDING_DEVICE_QA"
    }
    $platformStatuses["android"] = "BUILT_PENDING_DEVICE_TEST"
} else {
    $platformStatuses["android"] = "BLOCKED_NO_RELEASE_KEYSTORE"
}

# 7. Emit SHA256SUMS.txt + release-manifest.json
$sumsLines = @($manifestAssets | ForEach-Object { "$($_.sha256.ToLower())  $($_.file)" })
if ($sumsLines.Count -gt 0) {
    Set-Content -Path (Join-Path $OutDir "SHA256SUMS.txt") -Value $sumsLines -Encoding ASCII
}
$manifest = [ordered]@{
    schema_version = 1
    project = "JASHU: Tomb of the Eclipse"
    season = "Season 1: The Second Crown"
    version = $Version
    source_branch = $sourceBranch
    source_commit = $sourceCommit
    built_at_utc = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
    godot_version = $godotVer
    renderer = "gl_compatibility"
    release_status = $releaseStatus
    user_approved = $false
    atlas_sha256 = $atlasSha
    t034_generated_s1_absent = (-not (Test-Path "assets/audio/generated_s1"))
    platforms = $platformStatuses
    assets = $manifestAssets
}
$manifest | ConvertTo-Json -Depth 6 | Set-Content -Path (Join-Path $OutDir "release-manifest.json") -Encoding UTF8
Write-Output "Wrote $(Join-Path $OutDir 'release-manifest.json') and SHA256SUMS.txt"
