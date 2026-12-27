extends Node
## Single cohesive online identity, run-tracking, offline sync queue, and leaderboard service.
## Stores non-secret profile/stats/queue inside SaveManager.current_data["online_profile"]
## (zero competing campaign save systems) and stores bearer tokens separately under user://.
## Never ships admin keys, service-role keys, or fabricated players/ranks.

signal profile_changed(profile: Dictionary)
signal registration_finished(ok: bool, status_code: String, message: String)
signal leaderboard_loaded(board_key: String, payload: Dictionary)
signal leaderboard_error(board_key: String, code: String, message: String)
signal stats_loaded(payload: Dictionary)
signal run_sync_changed(sync_status: String)
signal campaign_verified(run_data: Dictionary)

const CONFIG_PATH: String = "user://leaderboard_config.json"
const TOKEN_PATH: String = "user://online_auth.bin"
const GAME_VERSION: String = "1.0.0"
const TOTAL_LEVELS: int = 16
const HEARTBEAT_INTERVAL_SEC: float = 30.0
const REQUEST_TIMEOUT_SEC: float = 8.0
const MAX_BACKOFF_SEC: float = 60.0
const MAX_QUEUE_LEN: int = 128

const RESERVED_NAMES: Array[String] = [
	"admin", "administrator", "root", "system", "server", "moderator", "mod",
	"staff", "official", "developer", "dev", "support", "helpdesk", "owner",
	"gm", "gamemaster", "null", "undefined", "anonymous", "guest", "bot",
	"jashu_dev", "jashuraj_admin", "eclipse_admin",
]

const PROFANITY_SUBSTRINGS: Array[String] = [
	"fuck", "shit", "bitch", "asshole", "bastard", "cunt", "nigger", "nigga",
	"faggot", "whore", "slut", "rape", "nazi", "hitler",
]

## Public HTTPS Worker endpoint (empty until creator deploys Cloudflare Worker).
## May be overridden via env var JASHU_API_BASE_URL or user://leaderboard_config.json.
var api_base_url: String = ""

var _auth_token: String = ""
var _tracking_level_num: int = 0
var _active_level_elapsed_sec: float = 0.0
var _level_deaths_cur: int = 0
var _level_retries_cur: int = 0
var _level_shard_cur: bool = false
var _manual_pause_reasons: Dictionary = {}
var _heartbeat_accum: float = 0.0
var _sync_in_flight: bool = false
var _sync_backoff_sec: float = 2.0
var _sync_retry_timer: float = 0.0
var _token_expired_halted: bool = false
var _active_http_nodes: Array[HTTPRequest] = []
var _id_seq: int = 0
var _leaderboard_cache: Dictionary = {}
var _offline_mode_forced: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load_config()
	_ensure_profile_defaults()
	_load_secure_token()
	if GameManager != null and not GameManager.pause_changed.is_connected(_on_game_pause_changed):
		GameManager.pause_changed.connect(_on_game_pause_changed)
	if not get_profile().get("display_name", "").is_empty() and not api_base_url.is_empty():
		call_deferred("_startup_verify_and_flush")


func _exit_tree() -> void:
	for req: HTTPRequest in _active_http_nodes:
		if is_instance_valid(req):
			req.cancel_request()
			req.queue_free()
	_active_http_nodes.clear()
	if GameManager != null and GameManager.pause_changed.is_connected(_on_game_pause_changed):
		GameManager.pause_changed.disconnect(_on_game_pause_changed)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		set_pause_reason("os_background", true)
		_persist_profile_snapshot()
	elif what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_WM_WINDOW_FOCUS_IN:
		set_pause_reason("os_background", false)


func _process(delta: float) -> void:
	var dt: float = minf(delta, 0.25)
	if _tracking_level_num > 0 and is_active_gameplay_ticking():
		_active_level_elapsed_sec += dt
		_heartbeat_accum += dt
		if _heartbeat_accum >= HEARTBEAT_INTERVAL_SEC:
			_heartbeat_accum = 0.0
			_send_heartbeat()

	# Exponential backoff flush for pending registration / offline queue.
	if not _sync_in_flight and not _token_expired_halted and not _offline_mode_forced and not api_base_url.is_empty():
		var prof: Dictionary = get_profile()
		var has_pending_reg: bool = not str(prof.get("display_name", "")).is_empty() and str(prof.get("registration_status", "")) == "PENDING SYNC"
		var queue: Array = prof.get("pending_queue", [])
		if has_pending_reg or not queue.is_empty():
			_sync_retry_timer -= dt
			if _sync_retry_timer <= 0.0:
				_sync_retry_timer = _sync_backoff_sec
				call_deferred("flush_pending_sync")


func _load_config() -> void:
	var env_url: String = OS.get_environment("JASHU_API_BASE_URL").strip_edges()
	if not env_url.is_empty():
		api_base_url = env_url.trim_suffix("/")
		return
	if FileAccess.file_exists(CONFIG_PATH):
		var f: FileAccess = FileAccess.open(CONFIG_PATH, FileAccess.READ)
		if f != null:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			f.close()
			if parsed is Dictionary:
				var u: String = str((parsed as Dictionary).get("api_base_url", "")).strip_edges().trim_suffix("/")
				if u.begins_with("https://") or u.begins_with("http://127.0.0.1") or u.begins_with("http://localhost"):
					api_base_url = u


func set_api_base_url(url: String, persist: bool = false) -> void:
	var clean: String = url.strip_edges().trim_suffix("/")
	if clean.is_empty() or clean.begins_with("https://") or clean.begins_with("http://127.0.0.1") or clean.begins_with("http://localhost"):
		api_base_url = clean
		_token_expired_halted = false
		if persist:
			var f: FileAccess = FileAccess.open(CONFIG_PATH, FileAccess.WRITE)
			if f != null:
				f.store_string(JSON.stringify({"api_base_url": api_base_url}))
				f.close()


func set_offline_mode_forced(forced: bool) -> void:
	_offline_mode_forced = forced


static func _default_level_stats() -> Dictionary:
	var m: Dictionary = {}
	for n: int in range(1, TOTAL_LEVELS + 1):
		m[str(n)] = {
			"level_number": n,
			"status": "NOT_STARTED",
			"best_time_seconds": null,
			"attempts": 0,
			"deaths": 0,
			"retries": 0,
			"shard_collected": false,
			"verification_status": "none",
		}
	return m


static func create_default_profile() -> Dictionary:
	return {
		"player_id": "",
		"display_name": "",
		"registration_status": "UNREGISTERED",
		"registration_idem_key": "",
		"registered_at": "",
		"token_expires_at": "",
		"active_run_id": "",
		"active_run_difficulty": "medium",
		"local_sessions": 0,
		"local_total_deaths": 0,
		"local_total_retries": 0,
		"local_total_active_seconds": 0.0,
		"local_levels": _default_level_stats(),
		"last_verified_campaign": {},
		"pending_queue": [],
	}


func _ensure_profile_defaults() -> Dictionary:
	var base: Dictionary = create_default_profile()
	var raw: Variant = SaveManager.current_data.get("online_profile", null)
	if typeof(raw) != TYPE_DICTIONARY:
		SaveManager.current_data["online_profile"] = base
		return base
	var cur: Dictionary = raw as Dictionary
	var out: Dictionary = base.duplicate(true)
	for k: Variant in cur.keys():
		if k == "local_levels" and typeof(cur[k]) == TYPE_DICTIONARY:
			var lvls: Dictionary = out["local_levels"]
			for lk: Variant in (cur[k] as Dictionary).keys():
				var v: Variant = (cur[k] as Dictionary)[lk]
				if typeof(v) == TYPE_DICTIONARY:
					lvls[str(lk)] = (v as Dictionary).duplicate(true)
			out["local_levels"] = lvls
		elif k == "pending_queue" and typeof(cur[k]) == TYPE_ARRAY:
			out["pending_queue"] = (cur[k] as Array).duplicate(true)
		elif typeof(cur[k]) == typeof(out.get(k, cur[k])):
			out[k] = cur[k]
	# Guard against corrupted status values.
	var st: String = str(out.get("registration_status", "UNREGISTERED"))
	if not ["UNREGISTERED", "PENDING SYNC", "REGISTERED", "VERIFIED", "OFFLINE", "TOKEN_EXPIRED"].has(st):
		out["registration_status"] = "UNREGISTERED" if str(out.get("display_name", "")).is_empty() else "PENDING SYNC"
	SaveManager.current_data["online_profile"] = out
	return out


func get_profile() -> Dictionary:
	return _ensure_profile_defaults().duplicate(true)


func needs_first_launch_registration() -> bool:
	var prof: Dictionary = _ensure_profile_defaults()
	return str(prof.get("display_name", "")).strip_edges().is_empty()


func get_registration_status() -> String:
	var prof: Dictionary = _ensure_profile_defaults()
	return str(prof.get("registration_status", "UNREGISTERED"))


func get_display_name() -> String:
	return str(_ensure_profile_defaults().get("display_name", ""))


func get_active_level_elapsed_sec() -> float:
	return _active_level_elapsed_sec


func is_active_gameplay_ticking() -> bool:
	if _tracking_level_num <= 0:
		return false
	if get_tree() != null and get_tree().paused:
		return false
	return _manual_pause_reasons.is_empty()


func set_pause_reason(reason: String, active: bool) -> void:
	var was_ticking: bool = is_active_gameplay_ticking()
	if active:
		_manual_pause_reasons[reason] = true
	else:
		_manual_pause_reasons.erase(reason)
	var now_ticking: bool = is_active_gameplay_ticking()
	if was_ticking and not now_ticking:
		_send_run_pause_resume(true)
	elif not was_ticking and now_ticking:
		_send_run_pause_resume(false)


func _on_game_pause_changed(is_paused: bool) -> void:
	set_pause_reason("pause_menu", is_paused)


func _token_passphrase() -> String:
	var uid: String = OS.get_unique_id()
	if uid.is_empty():
		uid = "jashu_local_device_slot"
	return ("jashu_eclipse_v1::" + uid).sha256_text()


func _save_secure_token(tok: String) -> void:
	_auth_token = tok
	if tok.is_empty():
		if FileAccess.file_exists(TOKEN_PATH):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(TOKEN_PATH))
		return
	var f: FileAccess = FileAccess.open_encrypted_with_pass(TOKEN_PATH, FileAccess.WRITE, _token_passphrase())
	if f == null:
		# Fallback if headless/platform keystore unavailable.
		f = FileAccess.open(TOKEN_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(tok)
		f.close()


func _load_secure_token() -> void:
	_auth_token = ""
	if not FileAccess.file_exists(TOKEN_PATH):
		return
	var f: FileAccess = FileAccess.open_encrypted_with_pass(TOKEN_PATH, FileAccess.READ, _token_passphrase())
	if f != null:
		var t: String = f.get_as_text().strip_edges()
		f.close()
		if t.length() >= 16:
			_auth_token = t
			return
	var fb: FileAccess = FileAccess.open(TOKEN_PATH, FileAccess.READ)
	if fb != null:
		var t2: String = fb.get_as_text().strip_edges()
		fb.close()
		if t2.length() >= 16 and t2.begins_with("jsh_"):
			_auth_token = t2


func _new_idempotency_key(prefix: String) -> String:
	_id_seq += 1
	return "%s_%d_%d_%d" % [prefix, int(Time.get_unix_time_from_system()), Time.get_ticks_usec() % 1000000, _id_seq]


func _platform_tag() -> String:
	if OS.has_feature("android"):
		return "android"
	if OS.has_feature("web"):
		return "web"
	if OS.has_feature("windows"):
		return "windows"
	if OS.has_feature("linux"):
		return "linux"
	if OS.has_feature("macos"):
		return "macos"
	return "unknown"


func _persist_profile_snapshot() -> void:
	SaveManager.save_game(SaveManager.current_data)


func validate_nickname_local(raw: String) -> Dictionary:
	var trimmed: String = raw.strip_edges()
	var lower: String = trimmed.to_lower()
	for i: int in range(raw.length()):
		var c: int = raw.unicode_at(i)
		if c < 32 or c > 126:
			return {"ok": false, "code": "NON_ASCII_NICKNAME", "message": "Use only English letters, numbers, and underscores."}
	if trimmed.contains("<") or trimmed.contains(">") or lower.contains("script"):
		return {"ok": false, "code": "INVALID_CHARACTERS", "message": "Nickname contains disallowed characters."}
	if trimmed.length() < 3 or trimmed.length() > 16:
		return {"ok": false, "code": "NICKNAME_LENGTH", "message": "Nickname must be 3 to 16 characters."}
	var rx := RegEx.new()
	rx.compile("^[A-Za-z0-9_]{3,16}$")
	if rx.search(trimmed) == null:
		return {"ok": false, "code": "INVALID_FORMAT", "message": "Use only letters, numbers, and underscores."}
	if RESERVED_NAMES.has(lower):
		return {"ok": false, "code": "RESERVED_NAME", "message": "That name is reserved."}
	var squashed: String = lower.replace("_", "")
	for bad: String in PROFANITY_SUBSTRINGS:
		if squashed.contains(bad):
			return {"ok": false, "code": "PROFANE_NAME", "message": "Please choose a respectful explorer name."}
	return {"ok": true, "display_name": trimmed}


func register_player(raw_nickname: String, force_offline: bool = false) -> void:
	var check: Dictionary = validate_nickname_local(raw_nickname)
	if not bool(check["ok"]):
		registration_finished.emit(false, str(check["code"]), str(check["message"]))
		return
	var nick: String = str(check["display_name"])
	var prof: Dictionary = _ensure_profile_defaults()
	var idem_key: String = str(prof.get("registration_idem_key", ""))
	if idem_key.is_empty() or str(prof.get("display_name", "")) != nick:
		idem_key = _new_idempotency_key("reg")
	prof["display_name"] = nick
	prof["registration_idem_key"] = idem_key
	prof["registration_status"] = "PENDING SYNC"
	SaveManager.current_data["online_profile"] = prof
	_persist_profile_snapshot()
	profile_changed.emit(get_profile())

	if force_offline or _offline_mode_forced or api_base_url.is_empty():
		run_sync_changed.emit("PENDING SYNC")
		registration_finished.emit(true, "PENDING_SYNC", "Saved offline as PENDING SYNC. Will sync once online.")
		return

	_perform_register_request(nick, idem_key, true)


func _perform_register_request(nick: String, idem_key: String, emit_signal: bool) -> void:
	var headers: Array[String] = ["Content-Type: application/json", "Idempotency-Key: " + idem_key]
	var body: String = JSON.stringify({"nickname": nick})
	_http_request(HTTPClient.METHOD_POST, "/v1/profile/register", headers, body, func(ok: bool, status: int, data: Dictionary, err_msg: String) -> void:
		var prof: Dictionary = _ensure_profile_defaults()
		if ok and (status == 200 or status == 201) and bool(data.get("ok", false)):
			var p_obj: Dictionary = data.get("player", {}) as Dictionary
			var a_obj: Dictionary = data.get("auth", {}) as Dictionary
			prof["player_id"] = str(p_obj.get("player_id", ""))
			prof["display_name"] = str(p_obj.get("display_name", nick))
			prof["registered_at"] = str(p_obj.get("registered_at", ""))
			prof["token_expires_at"] = str(a_obj.get("expires_at", ""))
			prof["registration_status"] = "VERIFIED"
			_token_expired_halted = false
			_sync_backoff_sec = 2.0
			if not str(a_obj.get("token", "")).is_empty():
				_save_secure_token(str(a_obj["token"]))
			SaveManager.current_data["online_profile"] = prof
			_persist_profile_snapshot()
			profile_changed.emit(get_profile())
			run_sync_changed.emit("VERIFIED")
			if emit_signal:
				registration_finished.emit(true, "VERIFIED", "Explorer registered and verified.")
			flush_pending_sync()
			return
		var err_obj: Dictionary = data.get("error", {}) as Dictionary
		var code: String = str(err_obj.get("code", "NETWORK_ERROR"))
		var msg: String = str(err_obj.get("message", err_msg if not err_msg.is_empty() else "Could not reach server. Saved as PENDING SYNC."))
		if status == 409 and code == "NICKNAME_TAKEN":
			prof["display_name"] = ""
			prof["registration_status"] = "UNREGISTERED"
			prof["registration_idem_key"] = ""
			SaveManager.current_data["online_profile"] = prof
			_persist_profile_snapshot()
			profile_changed.emit(get_profile())
			if emit_signal:
				registration_finished.emit(false, code, msg)
			return
		if status == 400:
			prof["display_name"] = ""
			prof["registration_status"] = "UNREGISTERED"
			SaveManager.current_data["online_profile"] = prof
			_persist_profile_snapshot()
			profile_changed.emit(get_profile())
			if emit_signal:
				registration_finished.emit(false, code, msg)
			return
		prof["registration_status"] = "PENDING SYNC"
		SaveManager.current_data["online_profile"] = prof
		_persist_profile_snapshot()
		profile_changed.emit(get_profile())
		run_sync_changed.emit("PENDING SYNC")
		if emit_signal:
			registration_finished.emit(true, "PENDING_SYNC", "Offline: saved as PENDING SYNC.")
	)


func _startup_verify_and_flush() -> void:
	if _offline_mode_forced or api_base_url.is_empty():
		return
	var prof: Dictionary = _ensure_profile_defaults()
	if str(prof.get("registration_status", "")) == "PENDING SYNC":
		flush_pending_sync()
		return
	if not _auth_token.is_empty():
		_http_request(HTTPClient.METHOD_GET, "/v1/profile/me", _auth_headers(), "", func(ok: bool, status: int, data: Dictionary, _err: String) -> void:
			if status == 401:
				var ec: String = str((data.get("error", {}) as Dictionary).get("code", "TOKEN_EXPIRED"))
				_handle_auth_failure(ec)
			elif ok and status == 200 and bool(data.get("ok", false)):
				var p: Dictionary = _ensure_profile_defaults()
				p["registration_status"] = "VERIFIED"
				SaveManager.current_data["online_profile"] = p
				_persist_profile_snapshot()
				profile_changed.emit(get_profile())
				flush_pending_sync()
		)


func _handle_auth_failure(code: String) -> void:
	_token_expired_halted = true
	var prof: Dictionary = _ensure_profile_defaults()
	prof["registration_status"] = "TOKEN_EXPIRED"
	SaveManager.current_data["online_profile"] = prof
	_persist_profile_snapshot()
	profile_changed.emit(get_profile())
	run_sync_changed.emit("TOKEN_EXPIRED")
	leaderboard_error.emit("auth", code, "Session expired. Please re-verify your explorer profile.")


func recover_corrupted_profile() -> void:
	_save_secure_token("")
	_token_expired_halted = false
	SaveManager.current_data["online_profile"] = create_default_profile()
	_persist_profile_snapshot()
	profile_changed.emit(get_profile())


func start_campaign_run(difficulty: String = "") -> void:
	var prof: Dictionary = _ensure_profile_defaults()
	var diff: String = DifficultyConfig.normalize_id(difficulty if not difficulty.is_empty() else SaveManager.get_difficulty())
	prof["active_run_difficulty"] = diff
	prof["local_sessions"] = int(prof.get("local_sessions", 0)) + 1
	prof["active_run_id"] = ""
	SaveManager.current_data["online_profile"] = prof
	_persist_profile_snapshot()
	_enqueue_event({
		"type": "run_start",
		"idem_key": _new_idempotency_key("rstart"),
		"difficulty": diff,
		"platform": _platform_tag(),
		"game_version": GAME_VERSION,
	})
	flush_pending_sync()


func notify_level_started(level_num: int, is_retry: bool = false) -> void:
	if level_num < 1 or level_num > TOTAL_LEVELS:
		return
	var prof: Dictionary = _ensure_profile_defaults()
	if str(prof.get("active_run_id", "")).is_empty() and level_num == 1:
		start_campaign_run(SaveManager.get_difficulty())
		prof = _ensure_profile_defaults()
	_tracking_level_num = level_num
	_active_level_elapsed_sec = 0.0
	_level_deaths_cur = 0
	_level_retries_cur = 1 if is_retry else 0
	_level_shard_cur = false
	_heartbeat_accum = 0.0
	_manual_pause_reasons.erase("pause_menu")
	_manual_pause_reasons.erase("level_complete")
	var lvls: Dictionary = prof["local_levels"]
	var row: Dictionary = lvls.get(str(level_num), {}) as Dictionary
	row["level_number"] = level_num
	row["attempts"] = int(row.get("attempts", 0)) + 1
	if is_retry:
		row["retries"] = int(row.get("retries", 0)) + 1
		prof["local_total_retries"] = int(prof.get("local_total_retries", 0)) + 1
	if str(row.get("status", "NOT_STARTED")) == "NOT_STARTED":
		row["status"] = "IN_PROGRESS"
	lvls[str(level_num)] = row
	prof["local_levels"] = lvls
	SaveManager.current_data["online_profile"] = prof
	_persist_profile_snapshot()
	_enqueue_event({
		"type": "level_start",
		"idem_key": _new_idempotency_key("lstart"),
		"level_number": level_num,
		"is_retry": is_retry,
	})
	flush_pending_sync()


func notify_player_death(level_num: int) -> void:
	if level_num < 1 or level_num > TOTAL_LEVELS:
		return
	_level_deaths_cur += 1
	var prof: Dictionary = _ensure_profile_defaults()
	prof["local_total_deaths"] = int(prof.get("local_total_deaths", 0)) + 1
	var lvls: Dictionary = prof["local_levels"]
	var row: Dictionary = lvls.get(str(level_num), {}) as Dictionary
	row["deaths"] = int(row.get("deaths", 0)) + 1
	lvls[str(level_num)] = row
	prof["local_levels"] = lvls
	SaveManager.current_data["online_profile"] = prof
	_persist_profile_snapshot()


func notify_checkpoint_respawn(_level_num: int) -> void:
	_manual_pause_reasons.erase("death_screen")


func notify_shard_collected(level_num: int) -> void:
	if level_num < 1 or level_num > TOTAL_LEVELS:
		return
	_level_shard_cur = true
	var prof: Dictionary = _ensure_profile_defaults()
	var lvls: Dictionary = prof["local_levels"]
	var row: Dictionary = lvls.get(str(level_num), {}) as Dictionary
	row["shard_collected"] = true
	lvls[str(level_num)] = row
	prof["local_levels"] = lvls
	SaveManager.current_data["online_profile"] = prof


func notify_level_completed(level_num: int, shard_override: bool = false) -> void:
	if level_num < 1 or level_num > TOTAL_LEVELS:
		return
	var elapsed: float = maxf(0.1, _active_level_elapsed_sec) if _tracking_level_num == level_num else 0.1
	var shard_got: bool = _level_shard_cur or shard_override
	var deaths: int = _level_deaths_cur
	var retries: int = _level_retries_cur
	_tracking_level_num = 0
	_manual_pause_reasons["level_complete"] = true

	var prof: Dictionary = _ensure_profile_defaults()
	var lvls: Dictionary = prof["local_levels"]
	var row: Dictionary = lvls.get(str(level_num), {}) as Dictionary
	var prev_best: Variant = row.get("best_time_seconds", null)
	if prev_best == null or elapsed < float(prev_best):
		row["best_time_seconds"] = elapsed
	row["status"] = "PENDING SYNC" if (api_base_url.is_empty() or _offline_mode_forced) else "PENDING SYNC"
	row["shard_collected"] = bool(row.get("shard_collected", false)) or shard_got
	lvls[str(level_num)] = row
	prof["local_levels"] = lvls
	prof["local_total_active_seconds"] = float(prof.get("local_total_active_seconds", 0.0)) + elapsed
	SaveManager.current_data["online_profile"] = prof
	_persist_profile_snapshot()

	_enqueue_event({
		"type": "level_complete",
		"idem_key": _new_idempotency_key("ldone"),
		"level_number": level_num,
		"active_play_seconds": elapsed,
		"deaths": deaths,
		"retries": retries,
		"shard_collected": shard_got,
		"offline_sync": _offline_mode_forced or api_base_url.is_empty(),
	})

	if level_num == TOTAL_LEVELS and _all_16_levels_completed_locally(prof):
		_enqueue_event({
			"type": "run_complete",
			"idem_key": _new_idempotency_key("rdone"),
		})
	flush_pending_sync()


func _all_16_levels_completed_locally(prof: Dictionary) -> bool:
	var lvls: Dictionary = prof.get("local_levels", {}) as Dictionary
	for n: int in range(1, TOTAL_LEVELS + 1):
		var r: Dictionary = lvls.get(str(n), {}) as Dictionary
		if r.get("best_time_seconds", null) == null:
			return false
	return true


func _enqueue_event(ev: Dictionary) -> void:
	var prof: Dictionary = _ensure_profile_defaults()
	var queue: Array = prof.get("pending_queue", [])
	# Deduplicate by idempotency key.
	var ik: String = str(ev.get("idem_key", ""))
	if not ik.is_empty():
		for item: Variant in queue:
			if item is Dictionary and str((item as Dictionary).get("idem_key", "")) == ik:
				return
	if queue.size() >= MAX_QUEUE_LEN:
		queue.pop_front()
	queue.append(ev)
	prof["pending_queue"] = queue
	SaveManager.current_data["online_profile"] = prof
	_persist_profile_snapshot()


func flush_pending_sync() -> void:
	if _sync_in_flight or _token_expired_halted or _offline_mode_forced or api_base_url.is_empty():
		return
	var prof: Dictionary = _ensure_profile_defaults()
	if str(prof.get("registration_status", "")) == "PENDING SYNC" and not str(prof.get("display_name", "")).is_empty():
		_sync_in_flight = true
		_perform_register_request(str(prof["display_name"]), str(prof["registration_idem_key"]), false)
		_sync_in_flight = false
		return
	if _auth_token.is_empty():
		return
	var queue: Array = prof.get("pending_queue", [])
	if queue.is_empty():
		return
	_sync_in_flight = true
	var ev: Dictionary = (queue[0] as Dictionary).duplicate(true)
	var ev_type: String = str(ev.get("type", ""))
	var path: String = ""
	var payload: Dictionary = {}
	var run_id: String = str(prof.get("active_run_id", ""))
	if ev_type == "run_start":
		path = "/v1/runs/start"
		payload = {"difficulty": ev.get("difficulty", "medium"), "platform": ev.get("platform", _platform_tag()), "game_version": ev.get("game_version", GAME_VERSION)}
	elif run_id.is_empty():
		_sync_in_flight = false
		_enqueue_front_run_start()
		return
	elif ev_type == "level_start":
		path = "/v1/levels/start"
		payload = {"run_id": run_id, "level_number": int(ev["level_number"]), "is_retry": bool(ev.get("is_retry", false))}
	elif ev_type == "level_complete":
		path = "/v1/levels/complete"
		payload = {
			"run_id": run_id,
			"level_number": int(ev["level_number"]),
			"active_play_seconds": float(ev["active_play_seconds"]),
			"deaths": int(ev.get("deaths", 0)),
			"retries": int(ev.get("retries", 0)),
			"shard_collected": bool(ev.get("shard_collected", false)),
			"offline_sync": bool(ev.get("offline_sync", false)),
		}
	elif ev_type == "run_complete":
		path = "/v1/runs/complete"
		payload = {"run_id": run_id}
	else:
		_pop_queue_head()
		_sync_in_flight = false
		return

	var headers: Array[String] = _auth_headers()
	headers.append("Idempotency-Key: " + str(ev.get("idem_key", _new_idempotency_key("ev"))))
	_http_request(HTTPClient.METHOD_POST, path, headers, JSON.stringify(payload), func(ok: bool, status: int, data: Dictionary, _err: String) -> void:
		_sync_in_flight = false
		if status == 401:
			_handle_auth_failure(str((data.get("error", {}) as Dictionary).get("code", "TOKEN_EXPIRED")))
			return
		if ok and (status == 200 or status == 201) and bool(data.get("ok", false)):
			_sync_backoff_sec = 2.0
			_pop_queue_head()
			var p: Dictionary = _ensure_profile_defaults()
			if ev_type == "run_start":
				p["active_run_id"] = str((data.get("run", {}) as Dictionary).get("run_id", ""))
			elif ev_type == "level_complete":
				var lr: Dictionary = data.get("level_result", {}) as Dictionary
				var ln: String = str(int(ev["level_number"]))
				var row: Dictionary = (p["local_levels"] as Dictionary).get(ln, {}) as Dictionary
				var vst: String = str(lr.get("verification_status", "verified"))
				row["status"] = "VERIFIED" if vst == "verified" else vst.to_upper()
				row["verification_status"] = vst
				(p["local_levels"] as Dictionary)[ln] = row
			elif ev_type == "run_complete":
				var rn: Dictionary = data.get("run", {}) as Dictionary
				p["last_verified_campaign"] = rn
				campaign_verified.emit(rn)
			SaveManager.current_data["online_profile"] = p
			_persist_profile_snapshot()
			run_sync_changed.emit("VERIFIED")
			call_deferred("flush_pending_sync")
		elif status >= 400 and status < 500 and status != 429:
			# Non-retryable client error (e.g. duplicate or sequence mismatch): drop cleanly so queue doesn't stall.
			_pop_queue_head()
			run_sync_changed.emit("UNVERIFIED")
		else:
			_sync_backoff_sec = minf(MAX_BACKOFF_SEC, _sync_backoff_sec * 2.0)
			_sync_retry_timer = _sync_backoff_sec
			run_sync_changed.emit("PENDING SYNC")
	)


func _enqueue_front_run_start() -> void:
	var prof: Dictionary = _ensure_profile_defaults()
	var queue: Array = prof.get("pending_queue", [])
	queue.push_front({
		"type": "run_start",
		"idem_key": _new_idempotency_key("rstart"),
		"difficulty": str(prof.get("active_run_difficulty", SaveManager.get_difficulty())),
		"platform": _platform_tag(),
		"game_version": GAME_VERSION,
	})
	prof["pending_queue"] = queue
	SaveManager.current_data["online_profile"] = prof
	_persist_profile_snapshot()


func _pop_queue_head() -> void:
	var prof: Dictionary = _ensure_profile_defaults()
	var queue: Array = prof.get("pending_queue", [])
	if not queue.is_empty():
		queue.pop_front()
	prof["pending_queue"] = queue
	SaveManager.current_data["online_profile"] = prof
	_persist_profile_snapshot()


func _send_heartbeat() -> void:
	var run_id: String = str(_ensure_profile_defaults().get("active_run_id", ""))
	if run_id.is_empty() or _auth_token.is_empty() or api_base_url.is_empty() or _offline_mode_forced:
		return
	_http_request(HTTPClient.METHOD_POST, "/v1/runs/heartbeat", _auth_headers(), JSON.stringify({"run_id": run_id}), func(_ok: bool, _st: int, _d: Dictionary, _e: String) -> void:
		pass
	)


func _send_run_pause_resume(paused: bool) -> void:
	var run_id: String = str(_ensure_profile_defaults().get("active_run_id", ""))
	if run_id.is_empty() or _auth_token.is_empty() or api_base_url.is_empty() or _offline_mode_forced:
		return
	var route: String = "/v1/runs/pause" if paused else "/v1/runs/resume"
	_http_request(HTTPClient.METHOD_POST, route, _auth_headers(), JSON.stringify({"run_id": run_id}), func(_ok: bool, _st: int, _d: Dictionary, _e: String) -> void:
		pass
	)


func fetch_fastest_campaign(page: int = 1, limit: int = 25, search: String = "") -> void:
	var q: String = "/v1/leaderboard/global?page=%d&limit=%d&search=%s" % [maxi(1, page), clampi(limit, 1, 100), search.uri_encode()]
	_fetch_board("fastest_campaign", q)


func fetch_first_finishers(page: int = 1, limit: int = 25, search: String = "") -> void:
	var q: String = "/v1/leaderboard/first-finishers?page=%d&limit=%d&search=%s" % [maxi(1, page), clampi(limit, 1, 100), search.uri_encode()]
	_fetch_board("first_finishers", q)


func fetch_level_leaderboard(level_num: int, page: int = 1, limit: int = 25, search: String = "") -> void:
	var ln: int = clampi(level_num, 1, TOTAL_LEVELS)
	var q: String = "/v1/leaderboard/level/%d?page=%d&limit=%d&search=%s" % [ln, maxi(1, page), clampi(limit, 1, 100), search.uri_encode()]
	_fetch_board("level_%d" % ln, q)


func _fetch_board(board_key: String, path: String) -> void:
	if _offline_mode_forced or api_base_url.is_empty():
		var cached: Dictionary = _leaderboard_cache.get(board_key, {}) as Dictionary
		if not cached.is_empty():
			cached["source"] = "CACHED"
			leaderboard_loaded.emit(board_key, cached)
		else:
			leaderboard_error.emit(board_key, "OFFLINE", "Leaderboard server is offline or not yet deployed.")
		return
	_http_request(HTTPClient.METHOD_GET, path, _auth_headers(), "", func(ok: bool, status: int, data: Dictionary, err_msg: String) -> void:
		if ok and status == 200 and bool(data.get("ok", false)):
			data["source"] = "LIVE"
			_leaderboard_cache[board_key] = data.duplicate(true)
			leaderboard_loaded.emit(board_key, data)
		else:
			var cached2: Dictionary = _leaderboard_cache.get(board_key, {}) as Dictionary
			if not cached2.is_empty():
				cached2["source"] = "CACHED"
				leaderboard_loaded.emit(board_key, cached2)
			else:
				var e_obj: Dictionary = data.get("error", {}) as Dictionary
				leaderboard_error.emit(board_key, str(e_obj.get("code", "NETWORK_ERROR")), str(e_obj.get("message", err_msg if not err_msg.is_empty() else "Could not load leaderboard.")))
	)


func build_local_stats_payload() -> Dictionary:
	var prof: Dictionary = _ensure_profile_defaults()
	var lvls_map: Dictionary = prof.get("local_levels", {}) as Dictionary
	var rows: Array[Dictionary] = []
	var started: int = 0
	var completed: int = 0
	var shards: int = 0
	var fastest: Variant = null
	var slowest: Variant = null
	for n: int in range(1, TOTAL_LEVELS + 1):
		var r: Dictionary = lvls_map.get(str(n), {}) as Dictionary
		var st: String = str(r.get("status", "NOT_STARTED"))
		var bt: Variant = r.get("best_time_seconds", null)
		if st != "NOT_STARTED":
			started += 1
		if bt != null:
			completed += 1
			var t_val: float = float(bt)
			if fastest == null or t_val < float(fastest["seconds"]):
				fastest = {"level_number": n, "seconds": t_val}
			if slowest == null or t_val > float(slowest["seconds"]):
				slowest = {"level_number": n, "seconds": t_val}
		if bool(r.get("shard_collected", false)):
			shards += 1
		rows.append({
			"level_number": n,
			"status": st,
			"best_time_seconds": bt,
			"attempts": int(r.get("attempts", 0)),
			"deaths": int(r.get("deaths", 0)),
			"shard_collected": bool(r.get("shard_collected", false)),
			"verification_status": str(r.get("verification_status", "none")),
		})
	var last_vc: Dictionary = prof.get("last_verified_campaign", {}) as Dictionary
	return {
		"ok": true,
		"source": "OFFLINE",
		"stats": {
			"player_id": str(prof.get("player_id", "")),
			"display_name": str(prof.get("display_name", "EXPLORER")),
			"global_rank": last_vc.get("fastest_rank", null),
			"first_finisher_rank": last_vc.get("first_finisher_rank", null),
			"levels_started": started,
			"levels_completed": completed,
			"completion_pct": snappedf(float(completed) / float(TOTAL_LEVELS) * 100.0, 0.1),
			"total_active_seconds": float(prof.get("local_total_active_seconds", 0.0)),
			"total_deaths": int(prof.get("local_total_deaths", 0)),
			"total_retries": int(prof.get("local_total_retries", 0)),
			"total_sessions": int(prof.get("local_sessions", 0)),
			"difficulty": str(prof.get("active_run_difficulty", SaveManager.get_difficulty())),
			"shards_collected": mini(4, shards),
			"best_campaign_time": last_vc.get("total_active_seconds", null),
			"best_campaign_rank": last_vc.get("fastest_rank", null),
			"completion_date": last_vc.get("completion_timestamp", null),
			"fastest_level": fastest,
			"slowest_level": slowest,
			"levels": rows,
		},
	}


func fetch_player_stats() -> void:
	if _offline_mode_forced or api_base_url.is_empty() or _auth_token.is_empty():
		stats_loaded.emit(build_local_stats_payload())
		return
	_http_request(HTTPClient.METHOD_GET, "/v1/players/me/stats", _auth_headers(), "", func(ok: bool, status: int, data: Dictionary, _err: String) -> void:
		if status == 401:
			_handle_auth_failure(str((data.get("error", {}) as Dictionary).get("code", "TOKEN_EXPIRED")))
			stats_loaded.emit(build_local_stats_payload())
			return
		if ok and status == 200 and bool(data.get("ok", false)):
			data["source"] = "LIVE"
			stats_loaded.emit(data)
		else:
			stats_loaded.emit(build_local_stats_payload())
	)


func _auth_headers() -> Array[String]:
	var h: Array[String] = ["Content-Type: application/json"]
	if not _auth_token.is_empty():
		h.append("Authorization: Bearer " + _auth_token)
	return h


func _http_request(method: HTTPClient.Method, path: String, headers: Array[String], body: String, cb: Callable) -> void:
	var req := HTTPRequest.new()
	req.timeout = REQUEST_TIMEOUT_SEC
	add_child(req)
	_active_http_nodes.append(req)
	var url: String = api_base_url + path
	req.request_completed.connect(func(result: int, response_code: int, _resp_headers: PackedStringArray, resp_body: PackedByteArray) -> void:
		_active_http_nodes.erase(req)
		req.queue_free()
		var raw: String = resp_body.get_string_from_utf8()
		var parsed: Variant = JSON.parse_string(raw) if not raw.is_empty() else {}
		var data: Dictionary = parsed as Dictionary if typeof(parsed) == TYPE_DICTIONARY else {}
		if result != HTTPRequest.RESULT_SUCCESS:
			cb.call(false, 0, data, "Network request failed (code %d)." % result)
			return
		cb.call(response_code >= 200 and response_code < 300, response_code, data, "")
	)
	var err: Error = req.request(url, PackedStringArray(headers), method, body)
	if err != OK:
		_active_http_nodes.erase(req)
		req.queue_free()
		cb.call(false, 0, {}, "Could not start network request (err=%d)." % err)
