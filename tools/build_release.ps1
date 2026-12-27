# Reproducible release export & secret/exclusion verification script (no signing secrets in Git).
param(
    [string]$GodotExe = "D:\tools\godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe",
    [switch]$ExportAndroid
)
$ErrorActionPreference = "Stop"

# Verify non-negotiable protections first.
if (-not (Test-Path "assets/sprites/player/jashu_sheet.png")) { throw "Missing jashu_sheet.png" }
$sha = (Get-FileHash -Algorithm SHA256 "assets/sprites/player/jashu_sheet.png").Hash
if ($sha -ne "484FF2044F2FCE88DED1730FF223B2BDB1577FCC99AE50146B8FD25F6DACC7D3") { throw "jashu_sheet.png hash mismatch: $sha" }
if (Test-Path "assets/audio/generated_s1") { throw "T-034 generated_s1 directory must stay absent" }

# Verify export_presets.cfg exists locally, enables INTERNET on Android, and excludes backend/*
$cfg = Get-Content "export_presets.cfg" -Raw
if ($cfg -notmatch "permissions/internet=true") { throw "Android permissions/internet=true missing in export_presets.cfg" }
if ($cfg -match "permissions/internet=false") { throw "Found permissions/internet=false in export_presets.cfg" }
if (([regex]::Matches($cfg, "backend/\*")).Count -lt 3) { throw "backend/* must be excluded in all 3 presets" }

# Verify zero admin/service secrets in client dirs
$hits = Select-String -Path "autoloads/*.gd","ui/*.gd","ui/components/*.gd","data/legal/release_config.json" -Pattern "ADMIN_MODERATION_TOKEN|IP_HASH_SALT|CLOUDFLARE_API_TOKEN|service_role|PRIVATE KEY" -ErrorAction SilentlyContinue
if ($hits) { throw "Secret reference found in client files!" }

Write-Output "Exporting Web release..."
& $GodotExe --headless --path . --export-release "Web" "exports/web/index.html"
if ($LASTEXITCODE -ne 0) { throw "Web export failed" }
if (Select-String -Path "exports/web/index.pck" -Pattern "0001_init.sql" -Quiet) { throw "Backend SQL leaked into Web PCK!" }
if (-not (Select-String -Path "exports/web/index.pck" -Pattern "TERMS_OF_USE_DRAFT.md" -Quiet)) { throw "legal/*.md missing from Web PCK!" }
$webHtml = Get-Content "exports/web/index.html" -Raw
if ($webHtml -notmatch "AWAKENING THE ECLIPSE" -or $webHtml -notmatch "data:image/webp;base64,") { throw "Custom Egyptian Web shell missing from exports/web/index.html!" }
if ($webHtml -match "#242424") { throw "Default Godot grey loading screen leaked into exports/web/index.html!" }
Write-Output ("Web HTML bytes: " + (Get-Item "exports/web/index.html").Length)
Write-Output ("Web PCK bytes: " + (Get-Item "exports/web/index.pck").Length)

if ($ExportAndroid) {
    Write-Output "Exporting Android debug APK..."
    & $GodotExe --headless --path . --export-debug "Android" "exports/android/jashu-tomb-of-the-eclipse.apk"
    if ($LASTEXITCODE -ne 0) { throw "Android export failed" }
    $apk = Get-Item "exports/android/jashu-tomb-of-the-eclipse.apk"
    Write-Output ("APK bytes: " + $apk.Length)
    $aapt = "C:\Users\4N0NYM0U5\AppData\Local\Android\Sdk\build-tools\35.0.1\aapt2.exe"
    if (Test-Path $aapt) {
        & $aapt dump permissions $apk.FullName
    }
}
