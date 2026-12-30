extends Node
## T-048 Online identity, consent ledger, fail-closed token vault, durable outbox,
## campaign/standalone run tracking, privacy/user-rights APIs, and moderation client.
## Stores non-secret profile/consent/outbox inside SaveManager.current_data["online_profile"].
## Fail-closed vault: never derives keys from device IDs, never writes plaintext tokens,
## NEVER transmits telemetry before 18+ eligibility + Terms + affirmative online opt-in.

signal profile_changed(profile: Dictionary)
signal consent_changed(consent: Dictionary)
signal registration_finished(ok: bool, status_code: String, message: String)
signal leaderboard_loaded(board_key: String, payload: Dictionary)
signal leaderboard_error(board_key: String, code: String, message: String)
signal stats_loaded(payload: Dictionary)
signal export_completed(ok: bool, payload: Dictionary, message: String)
signal deletion_status_changed(ok: bool, stage: String, payload: Dictionary, message: String)
signal correction_finished(ok: bool, message: String)
signal moderation_finished(ok: bool, action: String, message: String)
signal run_sync_changed(sync_status: String)
signal level_sync_acknowledged(level_num: int, verification_status: String)
signal campaign_verified(run_data: Dictionary)
signal connectivity_restored()

const RELEASE_CONFIG_PATH: String = "res://data/legal/release_config.json"
const USER_CONFIG_PATH: String = "user://leaderboard_config.json"
const GAME_VERSION: String = "0.0.2"
const DEFAULT_TERMS_VERSION: String = "1.0.0-draft"
const DEFAULT_PRIVACY_VERSION: String = "1.0.0-draft"
const TOTAL_LEVELS: int = 16
const HEARTBEAT_INTERVAL_SEC: float = 30.0
const REQUEST_TIMEOUT_SEC: float = 8.0
const MAX_BACKOFF_SEC: float = 60.0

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

var api_base_url: String = ""
var policy_base_url: String = ""
var current_terms_version: String = DEFAULT_TERMS_VERSION
var current_privacy_version: String = DEFAULT_PRIVACY_VERSION

## Fail-closed token vault: strictly in-memory unless a real native hardware keystore plugin exists.
var _auth_token: String = ""
var _refresh_token: String = ""
var _pending_recovery_code: String = ""
var _native_vault: Object = null

var _tracking_level_num: int = 0
var _active_level_elapsed_sec: float = 0.0
var _level_deaths_cur: int = 0
var _level_retries_cur: int = 0
var _level_shard_cur: bool = false
var _level_interrupted: bool = false
var _run_interrupted: bool = false
var _active_run_type: String = "campaign"
var _manual_pause_reasons: Dictionary = {}
var _heartbeat_accum: float = 0.0
var _sync_in_flight: bool = false
var _refresh_in_flight: bool = false
var _sync_backoff_sec: float = 2.0
var _sync_retry_timer: float = 0.0
var _token_expired_halted: bool = false
var _active_http_nodes: Array[HTTPRequest] = []
var _id_seq: int = 0
var _leaderboard_cache: Dictionary = {}
var _offline_mode_forced: bool = false
var _was_offline: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_bind_native_vault()
	_load_config()
	_ensure_profile_defaults()
	_load_tokens_from_vault()
	if GameManager != null and not GameManager.pause_changed.is_connected(_on_game_pause_changed):
		GameManager.pause_changed.connect(_on_game_pause_changed)
	if can_use_online_features() and not api_base_url.is_empty():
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
		if can_use_online_features() and not api_base_url.is_empty():
			connectivity_restored.emit()
			call_deferred("flush_pending_sync")


func _process(delta: float) -> void:
	var dt: float = minf(delta, 0.25)
	if _tracking_level_num > 0 and is_active_gameplay_ticking():
		_active_level_elapsed_sec += dt
		_heartbeat_accum += dt
		if _heartbeat_accum >= HEARTBEAT_INTERVAL_SEC:
			_heartbeat_accum = 0.0
			_send_heartbeat()

	# Durable outbox flush with exponential backoff — only when eligible & opted in!
	if not _sync_in_flight and not _token_expired_halted and not _offline_mode_forced and not api_base_url.is_empty():
		var prof: Dictionary = _ensure_profile_defaults()
		var queue: Array = prof.get("pending_queue", [])
		var has_pending_del: bool = not queue.is_empty() and str((queue[0] as Dictionary).get("type", "")).begins_with("delete")
		if has_pending_del or can_use_online_features():
			var has_pending_reg: bool = can_use_online_features() and not str(prof.get("display_name", "")).is_empty() and str(prof.get("registration_status", "")) == "PENDING SYNC"
			if has_pending_reg or not queue.is_empty():
				_sync_retry_timer -= dt
				if _sync_retry_timer <= 0.0:
					_sync_retry_timer = _sync_backoff_sec
					call_deferred("flush_pending_sync")


func _bind_native_vault() -> void:
	for sname: String in ["AndroidKeystoreVault", "AppleKeychainVault", "WindowsDPAPIVault"]:
		if Engine.has_singleton(sname):
			_native_vault = Engine.get_singleton(sname)
			return
	_native_vault = null


func get_secure_storage_mode() -> String:
	return "hardware_vault" if _native_vault != null else "memory_only_fail_closed"


func _save_tokens_to_vault(access_tok: String, refresh_tok: String) -> void:
	_auth_token = access_tok
	_refresh_token = refresh_tok
	if _native_vault != null and _native_vault.has_method("set_secret"):
		_native_vault.call("set_secret", "jashu_access_token", access_tok)
		_native_vault.call("set_secret", "jashu_refresh_token", refresh_tok)


func _load_tokens_from_vault() -> void:
	_auth_token = ""
	_refresh_token = ""
	if _native_vault != null and _native_vault.has_method("get_secret"):
		_auth_token = str(_native_vault.call("get_secret", "jashu_access_token"))
		_refresh_token = str(_native_vault.call("get_secret", "jashu_refresh_token"))


func clear_tokens_and_session() -> void:
	_save_tokens_to_vault("", "")
	_pending_recovery_code = ""
	_token_expired_halted = false


func take_pending_recovery_code() -> String:
	var c: String = _pending_recovery_code
	_pending_recovery_code = ""
	return c


func _load_config() -> void:
	if FileAccess.file_exists(RELEASE_CONFIG_PATH):
		var rf: FileAccess = FileAccess.open(RELEASE_CONFIG_PATH, FileAccess.READ)
		if rf != null:
			var parsed: Variant = JSON.parse_string(rf.get_as_text())
			rf.close()
			if parsed is Dictionary:
				var d: Dictionary = parsed as Dictionary
				var u: String = str(d.get("api_base_url", "")).strip_edges().trim_suffix("/")
				if _is_allowed_api_url(u):
					api_base_url = u
				policy_base_url = str(d.get("policy_base_url", "")).strip_edges().trim_suffix("/")
				var tv: String = str(d.get("terms_version", "")).strip_edges()
				var pv: String = str(d.get("privacy_notice_version", "")).strip_edges()
				if not tv.is_empty():
					current_terms_version = tv
				if not pv.is_empty():
					current_privacy_version = pv

	var env_url: String = OS.get_environment("JASHU_API_BASE_URL").strip_edges().trim_suffix("/")
	if not env_url.is_empty() and _is_allowed_api_url(env_url):
		api_base_url = env_url
		return

	if FileAccess.file_exists(USER_CONFIG_PATH):
		var f: FileAccess = FileAccess.open(USER_CONFIG_PATH, FileAccess.READ)
		if f != null:
			var p2: Variant = JSON.parse_string(f.get_as_text())
			f.close()
			if p2 is Dictionary:
				var u2: String = str((p2 as Dictionary).get("api_base_url", "")).strip_edges().trim_suffix("/")
				if _is_allowed_api_url(u2):
					api_base_url = u2


func _is_allowed_api_url(u: String) -> bool:
	return u.begins_with("https://") or u.begins_with("http://127.0.0.1") or u.begins_with("http://localhost")


func set_api_base_url(url: String, persist: bool = false) -> void:
	var clean: String = url.strip_edges().trim_suffix("/")
	if clean.is_empty() or _is_allowed_api_url(clean):
		api_base_url = clean
		_token_expired_halted = false
		if persist:
			var f: FileAccess = FileAccess.open(USER_CONFIG_PATH, FileAccess.WRITE)
			if f != null:
				f.store_string(JSON.stringify({"api_base_url": api_base_url}))
				f.close()


func set_offline_mode_forced(forced: bool) -> void:
	_offline_mode_forced = forced
	if forced and _tracking_level_num > 0:
		_level_interrupted = true
		_run_interrupted = true


func compute_legal_doc_hash() -> String:
	var raw: String = "%s|%s" % [current_terms_version, current_privacy_version]
	for p: String in ["res://legal/TERMS_OF_USE_DRAFT.md", "res://legal/PRIVACY_NOTICE_DRAFT.md"]:
		if FileAccess.file_exists(p):
			raw += "|" + FileAccess.get_file_as_string(p)
	return raw.sha256_text().substr(0, 32)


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


static func create_default_consent() -> Dictionary:
	return {
		"terms_accepted": false,
		"terms_version": "",
		"privacy_notice_acknowledged": false,
		"privacy_notice_version": "",
		"public_leaderboard_opt_in": false,
		"age_eligibility": "",
		"consented_at_utc": "",
		"withdrawn_at_utc": "",
		"locale": "en",
		"app_version": GAME_VERSION,
		"platform": "unknown",
		"doc_hash": "",
		"source_screen": "",
		"status": "pending",
	}


static func create_default_profile() -> Dictionary:
	return {
		"player_id": "",
		"display_name": "",
		"registration_status": "UNREGISTERED",
		"registration_idem_key": "",
		"registered_at": "",
		"token_expires_at": "",
		"active_run_id": "",
		"active_run_type": "campaign",
		"active_run_difficulty": "medium",
		"local_sessions": 0,
		"local_total_deaths": 0,
		"local_total_retries": 0,
		"local_total_active_seconds": 0.0,
		"local_levels": _default_level_stats(),
		"last_verified_campaign": {},
		"last_sync_error": {},
		"blocked_nicknames": [],
		"consent": create_default_consent(),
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
				if typeof((cur[k] as Dictionary)[lk]) == TYPE_DICTIONARY:
					lvls[str(lk)] = ((cur[k] as Dictionary)[lk] as Dictionary).duplicate(true)
			out["local_levels"] = lvls
		elif k == "consent" and typeof(cur[k]) == TYPE_DICTIONARY:
			var c_out: Dictionary = create_default_consent()
			for ck: Variant in (cur[k] as Dictionary).keys():
				c_out[ck] = (cur[k] as Dictionary)[ck]
			out["consent"] = c_out
		elif k == "pending_queue" and typeof(cur[k]) == TYPE_ARRAY:
			out["pending_queue"] = (cur[k] as Array).duplicate(true)
		elif k == "blocked_nicknames" and typeof(cur[k]) == TYPE_ARRAY:
			out["blocked_nicknames"] = (cur[k] as Array).duplicate(true)
		elif k == "last_sync_error" and typeof(cur[k]) == TYPE_DICTIONARY:
			out["last_sync_error"] = (cur[k] as Dictionary).duplicate(true)
		elif typeof(cur[k]) == typeof(out.get(k, cur[k])):
			out[k] = cur[k]
	var st: String = str(out.get("registration_status", "UNREGISTERED"))
	if not ["UNREGISTERED", "PENDING SYNC", "REGISTERED", "VERIFIED", "OFFLINE", "TOKEN_EXPIRED"].has(st):
		out["registration_status"] = "UNREGISTERED" if str(out.get("display_name", "")).is_empty() else "PENDING SYNC"
	SaveManager.current_data["online_profile"] = out
	return out


func get_profile() -> Dictionary:
	return _ensure_profile_defaults().duplicate(true)


func get_consent() -> Dictionary:
	return (_ensure_profile_defaults().get("consent", create_default_consent()) as Dictionary).duplicate(true)


func needs_agreement_gate() -> bool:
	var c: Dictionary = get_consent()
	if not bool(c.get("terms_accepted", false)):
		return true
	if not bool(c.get("privacy_notice_acknowledged", false)):
		return true
	if str(c.get("terms_version", "")) != current_terms_version:
		return true
	if str(c.get("privacy_notice_version", "")) != current_privacy_version:
		return true
	var age: String = str(c.get("age_eligibility", ""))
	if not ["18_plus", "under_18", "unknown"].has(age):
		return true
	return false


func is_age_eligible_for_online() -> bool:
	return str(get_consent().get("age_eligibility", "")) == "18_plus"


func is_public_leaderboard_opted_in() -> bool:
	return bool(get_consent().get("public_leaderboard_opt_in", false))


func can_use_online_features() -> bool:
	return (not needs_agreement_gate()) and is_age_eligible_for_online() and is_public_leaderboard_opted_in()


func record_agreement_decision(
	terms_ok: bool,
	privacy_ok: bool,
	age_choice: String,
	public_opt_in: bool,
	source_screen: String = "agreement_gate"
) -> bool:
	if not terms_ok or not privacy_ok:
		return false
	if not ["18_plus", "under_18", "unknown"].has(age_choice):
		return false
	# Conservative release default: under_18 or unknown MUST NOT opt into online features!
	var final_opt_in: bool = (public_opt_in and age_choice == "18_plus")
	var prof: Dictionary = _ensure_profile_defaults()
	var ts: String = Time.get_datetime_string_from_system(true, false) + "Z"
	var consent: Dictionary = {
		"terms_accepted": true,
		"terms_version": current_terms_version,
		"privacy_notice_acknowledged": true,
		"privacy_notice_version": current_privacy_version,
		"public_leaderboard_opt_in": final_opt_in,
		"age_eligibility": age_choice,
		"consented_at_utc": ts,
		"withdrawn_at_utc": "",
		"locale": OS.get_locale(),
		"app_version": GAME_VERSION,
		"platform": _platform_tag(),
		"doc_hash": compute_legal_doc_hash(),
		"source_screen": source_screen,
		"status": "active",
	}
	prof["consent"] = consent
	SaveManager.current_data["online_profile"] = prof
	_persist_profile_snapshot()
	consent_changed.emit(consent.duplicate(true))
	profile_changed.emit(get_profile())
	if final_opt_in and not _auth_token.is_empty() and not api_base_url.is_empty():
		update_server_consent(true, source_screen)
	return true


func needs_first_launch_registration() -> bool:
	if not can_use_online_features():
		return false
	return str(_ensure_profile_defaults().get("display_name", "")).strip_edges().is_empty()


func get_registration_status() -> String:
	if not is_age_eligible_for_online():
		return "OFFLINE ONLY"
	if not is_public_leaderboard_opted_in():
		return "OPTED OUT"
	var prof: Dictionary = _ensure_profile_defaults()
	var st: String = str(prof.get("registration_status", "UNREGISTERED"))
	if api_base_url.is_empty():
		return "PENDING SYNC" if (st == "PENDING SYNC" and not str(prof.get("display_name", "")).is_empty()) else "OFFLINE"
	return st


func get_sync_status_explanation() -> String:
	if not is_age_eligible_for_online():
		return "Offline only (under 18 or age unconfirmed). Progress stays local."
	if not is_public_leaderboard_opted_in():
		return "Leaderboard opt-in is OFF. Stats remain on this device."
	if api_base_url.is_empty():
		return "Queued locally as PENDING SYNC — cloud leaderboard server is not deployed yet."
	if _offline_mode_forced:
		return "Offline mode enabled. Stats are saved locally."
	if _token_expired_halted or (_auth_token.is_empty() and not get_display_name().is_empty()):
		return "Session locked (fail-closed vault) — enter recovery code in Privacy Settings to sync."
	var q_sz: int = get_pending_queue_size()
	if q_sz > 0:
		return "Syncing %d queued event(s) with cloud leaderboard..." % q_sz
	return "Connected and synchronized."


func get_display_name() -> String:
	return str(_ensure_profile_defaults().get("display_name", ""))


func get_active_level_elapsed_sec() -> float:
	return _active_level_elapsed_sec


func get_last_sync_error() -> Dictionary:
	return (_ensure_profile_defaults().get("last_sync_error", {}) as Dictionary).duplicate(true)


func get_pending_queue_size() -> int:
	return (_ensure_profile_defaults().get("pending_queue", []) as Array).size()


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
	if not is_age_eligible_for_online() and not force_offline:
		registration_finished.emit(false, "AGE_INELIGIBLE", "Online profiles require 18+ eligibility. Offline play remains available.")
		return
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

	if force_offline or _offline_mode_forced or api_base_url.is_empty() or not can_use_online_features():
		run_sync_changed.emit("PENDING SYNC" if can_use_online_features() else "OFFLINE")
		registration_finished.emit(true, "PENDING_SYNC", "Saved locally. Online sync requires deployment & opt-in.")
		return
	_perform_register_request(nick, idem_key, true)


func _perform_register_request(nick: String, idem_key: String, emit_signal: bool) -> void:
	if not can_use_online_features():
		_sync_in_flight = false
		return
	_sync_in_flight = true
	var c: Dictionary = get_consent()
	var headers: Array[String] = ["Content-Type: application/json", "Idempotency-Key: " + idem_key]
	var body: String = JSON.stringify({
		"nickname": nick,
		"age_verified_18_plus": is_age_eligible_for_online(),
		"public_leaderboard_opt_in": is_public_leaderboard_opted_in(),
		"terms_version": str(c.get("terms_version", current_terms_version)),
		"privacy_notice_version": str(c.get("privacy_notice_version", current_privacy_version)),
		"doc_hash": str(c.get("doc_hash", compute_legal_doc_hash())),
		"locale": str(c.get("locale", OS.get_locale())),
		"app_version": GAME_VERSION,
		"platform": _platform_tag(),
	})
	_http_request(HTTPClient.METHOD_POST, "/v1/profile/register", headers, body, func(ok: bool, status: int, data: Dictionary, err_msg: String) -> void:
		_sync_in_flight = false
		var prof: Dictionary = _ensure_profile_defaults()
		if ok and (status == 200 or status == 201) and bool(data.get("ok", false)):
			var p_obj: Dictionary = data.get("player", {}) as Dictionary
			var a_obj: Dictionary = data.get("auth", {}) as Dictionary
			prof["player_id"] = str(p_obj.get("player_id", ""))
			prof["display_name"] = str(p_obj.get("display_name", nick))
			prof["registered_at"] = str(p_obj.get("registered_at", ""))
			prof["token_expires_at"] = str(a_obj.get("expires_at", ""))
			prof["registration_status"] = "VERIFIED"
			_pending_recovery_code = str(a_obj.get("recovery_code", ""))
			_save_tokens_to_vault(str(a_obj.get("token", "")), str(a_obj.get("refresh_token", "")))
			_token_expired_halted = false
			_sync_backoff_sec = 2.0
			SaveManager.current_data["online_profile"] = prof
			_persist_profile_snapshot()
			profile_changed.emit(get_profile())
			run_sync_changed.emit("VERIFIED")
			if emit_signal:
				registration_finished.emit(true, "VERIFIED", "Explorer registered. Save your one-time recovery code in Privacy & Data Settings.")
			flush_pending_sync()
			return
		var err_obj: Dictionary = data.get("error", {}) as Dictionary
		var code: String = str(err_obj.get("code", "NETWORK_ERROR"))
		var msg: String = str(err_obj.get("message", err_msg if not err_msg.is_empty() else "Could not reach server. Saved locally as PENDING SYNC."))
		if status == 400 or status == 403 or status == 409:
			if code == "NICKNAME_TAKEN" or status == 400 or status == 403:
				prof["display_name"] = ""
				prof["registration_status"] = "UNREGISTERED"
				prof["registration_idem_key"] = ""
			SaveManager.current_data["online_profile"] = prof
			_persist_profile_snapshot()
			profile_changed.emit(get_profile())
			if emit_signal:
				registration_finished.emit(false, code, msg)
			return
		prof["registration_status"] = "PENDING SYNC"
		_was_offline = true
		SaveManager.current_data["online_profile"] = prof
		_persist_profile_snapshot()
		profile_changed.emit(get_profile())
		run_sync_changed.emit("PENDING SYNC")
		if emit_signal:
			registration_finished.emit(true, "PENDING_SYNC", "Offline: saved as PENDING SYNC.")
	)


func try_refresh_session(on_done: Callable = Callable()) -> void:
	if _refresh_in_flight or _refresh_token.is_empty() or api_base_url.is_empty() or _offline_mode_forced:
		if on_done.is_valid():
			on_done.call(false)
		return
	_refresh_in_flight = true
	_http_request(HTTPClient.METHOD_POST, "/v1/auth/refresh", ["Content-Type: application/json"], JSON.stringify({"refresh_token": _refresh_token}), func(ok: bool, status: int, data: Dictionary, _err: String) -> void:
		_refresh_in_flight = false
		if ok and status == 200 and bool(data.get("ok", false)):
			var a: Dictionary = data.get("auth", {}) as Dictionary
			_save_tokens_to_vault(str(a.get("token", "")), str(a.get("refresh_token", "")))
			var prof: Dictionary = _ensure_profile_defaults()
			prof["token_expires_at"] = str(a.get("expires_at", ""))
			prof["registration_status"] = "VERIFIED"
			_token_expired_halted = false
			SaveManager.current_data["online_profile"] = prof
			_persist_profile_snapshot()
			profile_changed.emit(get_profile())
			if on_done.is_valid():
				on_done.call(true)
			flush_pending_sync()
		else:
			_handle_auth_failure(str((data.get("error", {}) as Dictionary).get("code", "TOKEN_EXPIRED")))
			if on_done.is_valid():
				on_done.call(false)
	)


func recover_with_code(nickname: String, recovery_code: String, on_done: Callable = Callable()) -> void:
	if api_base_url.is_empty() or _offline_mode_forced:
		if on_done.is_valid():
			on_done.call(false, "Server is offline.")
		return
	_http_request(HTTPClient.METHOD_POST, "/v1/auth/recover", ["Content-Type: application/json"], JSON.stringify({"nickname": nickname.strip_edges(), "recovery_code": recovery_code.strip_edges()}), func(ok: bool, status: int, data: Dictionary, err_msg: String) -> void:
		if ok and status == 200 and bool(data.get("ok", false)):
			var p: Dictionary = data.get("player", {}) as Dictionary
			var a: Dictionary = data.get("auth", {}) as Dictionary
			_save_tokens_to_vault(str(a.get("token", "")), str(a.get("refresh_token", "")))
			_pending_recovery_code = str(a.get("recovery_code", ""))
			var prof: Dictionary = _ensure_profile_defaults()
			prof["player_id"] = str(p.get("player_id", ""))
			prof["display_name"] = str(p.get("display_name", nickname))
			prof["token_expires_at"] = str(a.get("expires_at", ""))
			prof["registration_status"] = "VERIFIED"
			_token_expired_halted = false
			SaveManager.current_data["online_profile"] = prof
			_persist_profile_snapshot()
			profile_changed.emit(get_profile())
			if on_done.is_valid():
				on_done.call(true, "Session recovered. Save your new recovery code.")
		else:
			var msg: String = str((data.get("error", {}) as Dictionary).get("message", err_msg))
			if on_done.is_valid():
				on_done.call(false, msg)
	)


func update_server_consent(public_opt_in: bool, source_screen: String = "privacy_settings") -> void:
	var prof: Dictionary = _ensure_profile_defaults()
	var c: Dictionary = prof["consent"] as Dictionary
	c["public_leaderboard_opt_in"] = public_opt_in and is_age_eligible_for_online()
	c["withdrawn_at_utc"] = "" if bool(c["public_leaderboard_opt_in"]) else (Time.get_datetime_string_from_system(true, false) + "Z")
	c["status"] = "active" if bool(c["public_leaderboard_opt_in"]) else "withdrawn"
	prof["consent"] = c
	SaveManager.current_data["online_profile"] = prof
	_persist_profile_snapshot()
	consent_changed.emit(c.duplicate(true))
	if _auth_token.is_empty() or api_base_url.is_empty() or _offline_mode_forced:
		return
	var route: String = "/v1/privacy/consent" if bool(c["public_leaderboard_opt_in"]) else "/v1/privacy/consent/withdraw"
	var body: String = JSON.stringify({
		"terms_version": current_terms_version,
		"privacy_notice_version": current_privacy_version,
		"doc_hash": compute_legal_doc_hash(),
		"public_leaderboard_consent": bool(c["public_leaderboard_opt_in"]),
		"locale": OS.get_locale(),
		"app_version": GAME_VERSION,
		"platform": _platform_tag(),
		"source_screen": source_screen,
	})
	_http_request(HTTPClient.METHOD_POST, route, _auth_headers(), body, func(_ok: bool, _st: int, _d: Dictionary, _e: String) -> void:
		profile_changed.emit(get_profile())
	)


func opt_out_public_leaderboard() -> void:
	update_server_consent(false, "privacy_opt_out")
	_leaderboard_cache.clear()
	if not _auth_token.is_empty() and not api_base_url.is_empty() and not _offline_mode_forced:
		_http_request(HTTPClient.METHOD_POST, "/v1/privacy/leaderboard-opt-out", _auth_headers(), "{}", func(_ok: bool, _st: int, _d: Dictionary, _e: String) -> void:
			pass
		)


func request_account_export() -> void:
	if _auth_token.is_empty() or api_base_url.is_empty() or _offline_mode_forced:
		# Always allow exporting local device data even offline!
		export_completed.emit(true, {"source": "LOCAL_ONLY", "online_profile": get_profile()}, "Exported local device profile (server offline).")
		return
	_http_request(HTTPClient.METHOD_GET, "/v1/account/export", _auth_headers(), "", func(ok: bool, status: int, data: Dictionary, err_msg: String) -> void:
		if ok and status == 200 and bool(data.get("ok", false)):
			export_completed.emit(true, data, "Exported server account data.")
		else:
			export_completed.emit(false, {}, str((data.get("error", {}) as Dictionary).get("message", err_msg)))
	)


func request_profile_correction(new_nickname: String) -> void:
	var chk: Dictionary = validate_nickname_local(new_nickname)
	if not bool(chk["ok"]):
		correction_finished.emit(false, str(chk["message"]))
		return
	if _auth_token.is_empty() or api_base_url.is_empty() or _offline_mode_forced:
		var p: Dictionary = _ensure_profile_defaults()
		p["display_name"] = str(chk["display_name"])
		SaveManager.current_data["online_profile"] = p
		_persist_profile_snapshot()
		profile_changed.emit(get_profile())
		correction_finished.emit(true, "Nickname updated locally (offline).")
		return
	_http_request(HTTPClient.METHOD_POST, "/v1/profile/correction", _auth_headers(), JSON.stringify({"new_nickname": str(chk["display_name"])}), func(ok: bool, status: int, data: Dictionary, err_msg: String) -> void:
		if ok and status == 200 and bool(data.get("ok", false)):
			var p2: Dictionary = _ensure_profile_defaults()
			p2["display_name"] = str(data.get("display_name", chk["display_name"]))
			SaveManager.current_data["online_profile"] = p2
			_persist_profile_snapshot()
			profile_changed.emit(get_profile())
			correction_finished.emit(true, "Nickname updated on server.")
		else:
			correction_finished.emit(false, str((data.get("error", {}) as Dictionary).get("message", err_msg)))
	)


func request_account_deletion(reason: String = "user_requested") -> void:
	if _auth_token.is_empty() or api_base_url.is_empty() or _offline_mode_forced:
		_enqueue_event({"type": "delete_offline", "idem_key": _new_idempotency_key("del"), "reason": reason})
		deletion_status_changed.emit(true, "queued_offline", {}, "Deletion request queued locally. Server deletion completes once connected.")
		return
	_http_request(HTTPClient.METHOD_POST, "/v1/account/delete/request", _auth_headers(), JSON.stringify({"reason": reason}), func(ok: bool, status: int, data: Dictionary, err_msg: String) -> void:
		if ok and status == 200 and bool(data.get("ok", false)):
			deletion_status_changed.emit(true, "confirm_ready", data, "Confirm permanent deletion below.")
		else:
			deletion_status_changed.emit(false, "error", {}, str((data.get("error", {}) as Dictionary).get("message", err_msg)))
	)


func confirm_account_deletion(request_id: String, confirm_token: String) -> void:
	_http_request(HTTPClient.METHOD_POST, "/v1/account/delete/confirm", _auth_headers(), JSON.stringify({"request_id": request_id, "confirm_token": confirm_token}), func(ok: bool, status: int, data: Dictionary, err_msg: String) -> void:
		if ok and status == 200 and bool(data.get("deleted", false)):
			clear_tokens_and_session()
			_leaderboard_cache.clear()
			var fresh: Dictionary = create_default_profile()
			fresh["consent"] = get_consent()
			fresh["consent"]["public_leaderboard_opt_in"] = false
			SaveManager.current_data["online_profile"] = fresh
			_persist_profile_snapshot()
			profile_changed.emit(get_profile())
			deletion_status_changed.emit(true, "completed", data, "Online account deleted and tokens revoked.")
		else:
			deletion_status_changed.emit(false, "error", {}, str((data.get("error", {}) as Dictionary).get("message", err_msg)))
	)


func submit_moderation_report(target_name: String, reason: String, note: String = "") -> void:
	if _auth_token.is_empty() or api_base_url.is_empty() or _offline_mode_forced:
		moderation_finished.emit(false, "report", "Cannot send report while offline or not deployed.")
		return
	_http_request(HTTPClient.METHOD_POST, "/v1/moderation/report", _auth_headers(), JSON.stringify({"target_display_name": target_name, "reason": reason, "note": note}), func(ok: bool, status: int, data: Dictionary, err_msg: String) -> void:
		if ok and (status == 200 or status == 201):
			moderation_finished.emit(true, "report", "Report submitted for moderator review.")
		else:
			moderation_finished.emit(false, "report", str((data.get("error", {}) as Dictionary).get("message", err_msg)))
	)


func block_nickname(target_name: String, unblock: bool = false) -> void:
	var clean: String = target_name.strip_edges()
	if clean.is_empty():
		return
	var prof: Dictionary = _ensure_profile_defaults()
	var list: Array = prof.get("blocked_nicknames", [])
	if unblock:
		list.erase(clean)
	elif not list.has(clean):
		list.append(clean)
	prof["blocked_nicknames"] = list
	SaveManager.current_data["online_profile"] = prof
	_persist_profile_snapshot()
	if not _auth_token.is_empty() and not api_base_url.is_empty() and not _offline_mode_forced:
		_http_request(HTTPClient.METHOD_POST, "/v1/moderation/block", _auth_headers(), JSON.stringify({"blocked_display_name": clean, "unblock": unblock}), func(_ok: bool, _st: int, _d: Dictionary, _e: String) -> void:
			pass
		)
	moderation_finished.emit(true, "block", ("Unblocked " if unblock else "Hidden ") + clean + ".")


func get_blocked_nicknames() -> Array:
	return (_ensure_profile_defaults().get("blocked_nicknames", []) as Array).duplicate()


func _startup_verify_and_flush() -> void:
	if _offline_mode_forced or api_base_url.is_empty() or not can_use_online_features():
		return
	if str(_ensure_profile_defaults().get("registration_status", "")) == "PENDING SYNC":
		flush_pending_sync()
		return
	if not _auth_token.is_empty():
		_http_request(HTTPClient.METHOD_GET, "/v1/profile/me", _auth_headers(), "", func(ok: bool, status: int, data: Dictionary, _err: String) -> void:
			if status == 401:
				if not _refresh_token.is_empty():
					try_refresh_session()
				else:
					_handle_auth_failure(str((data.get("error", {}) as Dictionary).get("code", "TOKEN_EXPIRED")))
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
	leaderboard_error.emit("auth", code, "Session expired. Refresh or recover with your recovery code.")


func recover_corrupted_profile() -> void:
	clear_tokens_and_session()
	SaveManager.current_data["online_profile"] = create_default_profile()
	_persist_profile_snapshot()
	profile_changed.emit(get_profile())


func start_campaign_run(difficulty: String = "", run_type: String = "campaign") -> void:
	var prof: Dictionary = _ensure_profile_defaults()
	var diff: String = DifficultyConfig.normalize_id(difficulty if not difficulty.is_empty() else SaveManager.get_difficulty())
	_active_run_type = "standalone" if run_type == "standalone" else "campaign"
	_run_interrupted = _offline_mode_forced or api_base_url.is_empty()
	prof["active_run_difficulty"] = diff
	prof["active_run_type"] = _active_run_type
	prof["local_sessions"] = int(prof.get("local_sessions", 0)) + 1
	prof["active_run_id"] = ""
	SaveManager.current_data["online_profile"] = prof
	_persist_profile_snapshot()
	if not can_use_online_features():
		return
	_enqueue_event({
		"type": "run_start",
		"run_type": _active_run_type,
		"idem_key": _new_idempotency_key("rstart"),
		"difficulty": diff,
		"platform": _platform_tag(),
		"game_version": GAME_VERSION,
	})
	flush_pending_sync()


func notify_level_started(level_num: int, is_retry: bool = false, is_standalone: bool = false) -> void:
	if level_num < 1 or level_num > TOTAL_LEVELS:
		return
	var prof: Dictionary = _ensure_profile_defaults()
	# Direct Chapter Select L02-L16 starts a standalone run rather than corrupting campaign sequence!
	if str(prof.get("active_run_id", "")).is_empty():
		if is_standalone or level_num > 1:
			start_campaign_run(SaveManager.get_difficulty(), "standalone")
		else:
			start_campaign_run(SaveManager.get_difficulty(), "campaign")
		prof = _ensure_profile_defaults()

	_tracking_level_num = level_num
	_active_level_elapsed_sec = 0.0
	_level_deaths_cur = 0
	_level_retries_cur = 1 if is_retry else 0
	_level_shard_cur = false
	_level_interrupted = _offline_mode_forced or api_base_url.is_empty()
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
	if not can_use_online_features():
		return
	_enqueue_event({
		"type": "level_start",
		"idem_key": _new_idempotency_key("lstart"),
		"level_number": level_num,
		"is_retry": is_retry,
		"offline_sync": _level_interrupted,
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
	var interrupted: bool = _level_interrupted or _run_interrupted or _offline_mode_forced or api_base_url.is_empty()
	_tracking_level_num = 0
	_manual_pause_reasons["level_complete"] = true

	var prof: Dictionary = _ensure_profile_defaults()
	var lvls: Dictionary = prof["local_levels"]
	var row: Dictionary = lvls.get(str(level_num), {}) as Dictionary
	var prev_best: Variant = row.get("best_time_seconds", null)
	if prev_best == null or elapsed < float(prev_best):
		row["best_time_seconds"] = elapsed
	row["status"] = "OFFLINE" if not can_use_online_features() or api_base_url.is_empty() else "PENDING SYNC"
	row["shard_collected"] = bool(row.get("shard_collected", false)) or shard_got
	lvls[str(level_num)] = row
	prof["local_levels"] = lvls
	prof["local_total_active_seconds"] = float(prof.get("local_total_active_seconds", 0.0)) + elapsed
	SaveManager.current_data["online_profile"] = prof
	_persist_profile_snapshot()

	if not can_use_online_features():
		run_sync_changed.emit("OFFLINE")
		return

	run_sync_changed.emit("SYNCING")
	_enqueue_event({
		"type": "level_complete",
		"idem_key": _new_idempotency_key("ldone"),
		"level_number": level_num,
		"active_play_seconds": elapsed,
		"deaths": deaths,
		"retries": retries,
		"shard_collected": shard_got,
		"is_interrupted": interrupted,
		"offline_sync": interrupted,
	})
	if _active_run_type == "campaign" and level_num == TOTAL_LEVELS and _all_16_levels_completed_locally(prof):
		_enqueue_event({"type": "run_complete", "idem_key": _new_idempotency_key("rdone")})
	flush_pending_sync()


func _all_16_levels_completed_locally(prof: Dictionary) -> bool:
	var lvls: Dictionary = prof.get("local_levels", {}) as Dictionary
	for n: int in range(1, TOTAL_LEVELS + 1):
		var r: Dictionary = lvls.get(str(n), {}) as Dictionary
		if r.get("best_time_seconds", null) == null:
			return false
	return true


# Durable ordered outbox: never discards gameplay, consent, or deletion events on overflow!
func _enqueue_event(ev: Dictionary) -> void:
	var prof: Dictionary = _ensure_profile_defaults()
	var queue: Array = prof.get("pending_queue", [])
	var ik: String = str(ev.get("idem_key", ""))
	if not ik.is_empty():
		for item: Variant in queue:
			if item is Dictionary and str((item as Dictionary).get("idem_key", "")) == ik:
				return
	queue.append(ev)
	prof["pending_queue"] = queue
	SaveManager.current_data["online_profile"] = prof
	_persist_profile_snapshot()


func flush_pending_sync() -> void:
	if _sync_in_flight or _token_expired_halted or _offline_mode_forced or api_base_url.is_empty():
		return
	var prof: Dictionary = _ensure_profile_defaults()
	var queue: Array = prof.get("pending_queue", [])
	if queue.is_empty():
		if can_use_online_features() and str(prof.get("registration_status", "")) == "PENDING SYNC" and not str(prof.get("display_name", "")).is_empty():
			_sync_in_flight = true
			_perform_register_request(str(prof["display_name"]), str(prof["registration_idem_key"]), false)
		return
	if _auth_token.is_empty():
		return
	var ev: Dictionary = (queue[0] as Dictionary).duplicate(true)
	var ev_type: String = str(ev.get("type", ""))
	if ev_type != "delete_offline" and not can_use_online_features():
		return
	_sync_in_flight = true
	var path: String = ""
	var payload: Dictionary = {}
	var run_id: String = str(prof.get("active_run_id", ""))
	if ev_type == "delete_offline":
		_sync_in_flight = false
		request_account_deletion(str(ev.get("reason", "offline_queued")))
		_pop_queue_head()
		return
	elif ev_type == "run_start":
		path = "/v1/runs/start"
		payload = {"run_type": str(ev.get("run_type", "campaign")), "difficulty": ev.get("difficulty", "medium"), "platform": ev.get("platform", _platform_tag()), "game_version": ev.get("game_version", GAME_VERSION)}
	elif run_id.is_empty():
		_sync_in_flight = false
		_enqueue_front_run_start()
		return
	elif ev_type == "level_start":
		path = "/v1/levels/start"
		payload = {"run_id": run_id, "level_number": int(ev["level_number"]), "is_retry": bool(ev.get("is_retry", false)), "offline_sync": bool(ev.get("offline_sync", false))}
	elif ev_type == "level_complete":
		path = "/v1/levels/complete"
		payload = {
			"run_id": run_id,
			"level_number": int(ev["level_number"]),
			"active_play_seconds": float(ev["active_play_seconds"]),
			"deaths": int(ev.get("deaths", 0)),
			"retries": int(ev.get("retries", 0)),
			"shard_collected": bool(ev.get("shard_collected", false)),
			"is_interrupted": bool(ev.get("is_interrupted", false)),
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
	_http_request(HTTPClient.METHOD_POST, path, headers, JSON.stringify(payload), func(ok: bool, status: int, data: Dictionary, err_msg: String) -> void:
		_sync_in_flight = false
		if status == 401:
			if not _refresh_token.is_empty():
				try_refresh_session()
			else:
				_handle_auth_failure(str((data.get("error", {}) as Dictionary).get("code", "TOKEN_EXPIRED")))
			return
		if ok and (status == 200 or status == 201) and bool(data.get("ok", false)):
			if _was_offline:
				_was_offline = false
				connectivity_restored.emit()
			_sync_backoff_sec = 2.0
			_pop_queue_head()
			var p: Dictionary = _ensure_profile_defaults()
			p["last_sync_error"] = {}
			if ev_type == "run_start":
				p["active_run_id"] = str((data.get("run", {}) as Dictionary).get("run_id", ""))
			elif ev_type == "level_complete":
				var lr: Dictionary = data.get("level_result", {}) as Dictionary
				var ln: int = int(ev["level_number"])
				var row: Dictionary = (p["local_levels"] as Dictionary).get(str(ln), {}) as Dictionary
				var vst: String = str(lr.get("verification_status", "verified"))
				row["status"] = "VERIFIED" if vst == "verified" else vst.to_upper()
				row["verification_status"] = vst
				(p["local_levels"] as Dictionary)[str(ln)] = row
				level_sync_acknowledged.emit(ln, vst)
			elif ev_type == "run_complete":
				var rn: Dictionary = data.get("run", {}) as Dictionary
				p["last_verified_campaign"] = rn
				campaign_verified.emit(rn)
			SaveManager.current_data["online_profile"] = p
			_persist_profile_snapshot()
			run_sync_changed.emit("VERIFIED")
			call_deferred("flush_pending_sync")
		elif status == 409:
			# Preserve error metadata for reconciliation rather than silently discarding.
			var p_conf: Dictionary = _ensure_profile_defaults()
			p_conf["last_sync_error"] = {"event_type": ev_type, "idem_key": ev.get("idem_key", ""), "status": status, "code": str((data.get("error", {}) as Dictionary).get("code", "CONFLICT")), "message": str((data.get("error", {}) as Dictionary).get("message", err_msg))}
			SaveManager.current_data["online_profile"] = p_conf
			_persist_profile_snapshot()
			run_sync_changed.emit("UNVERIFIED")
		elif status >= 400 and status < 500 and status != 429:
			# Record conflict/error visibly and halt auto-retry loop so no event is silently lost!
			var p_err: Dictionary = _ensure_profile_defaults()
			p_err["last_sync_error"] = {"event_type": ev_type, "idem_key": ev.get("idem_key", ""), "status": status, "code": str((data.get("error", {}) as Dictionary).get("code", "CLIENT_ERROR")), "message": str((data.get("error", {}) as Dictionary).get("message", err_msg))}
			SaveManager.current_data["online_profile"] = p_err
			_persist_profile_snapshot()
			run_sync_changed.emit("UNVERIFIED")
		else:
			_was_offline = true
			if _tracking_level_num > 0:
				_level_interrupted = true
				_run_interrupted = true
			_sync_backoff_sec = minf(MAX_BACKOFF_SEC, _sync_backoff_sec * 2.0)
			_sync_retry_timer = _sync_backoff_sec
			run_sync_changed.emit("PENDING SYNC")
	)


func _enqueue_front_run_start() -> void:
	var prof: Dictionary = _ensure_profile_defaults()
	var queue: Array = prof.get("pending_queue", [])
	queue.push_front({
		"type": "run_start",
		"run_type": str(prof.get("active_run_type", "campaign")),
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
	if run_id.is_empty() or _auth_token.is_empty() or api_base_url.is_empty() or _offline_mode_forced or not can_use_online_features():
		_level_interrupted = true
		return
	_http_request(HTTPClient.METHOD_POST, "/v1/runs/heartbeat", _auth_headers(), JSON.stringify({"run_id": run_id}), func(ok: bool, _st: int, _d: Dictionary, _e: String) -> void:
		if not ok:
			_level_interrupted = true
			_run_interrupted = true
	)


func _send_run_pause_resume(paused: bool) -> void:
	var run_id: String = str(_ensure_profile_defaults().get("active_run_id", ""))
	if run_id.is_empty() or _auth_token.is_empty() or api_base_url.is_empty() or _offline_mode_forced or not can_use_online_features():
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
			leaderboard_error.emit(board_key, "NOT_DEPLOYED" if api_base_url.is_empty() else "OFFLINE", "Online leaderboard server is not yet deployed for this build.")
		return
	_http_request(HTTPClient.METHOD_GET, path, _auth_headers(), "", func(ok: bool, status: int, data: Dictionary, err_msg: String) -> void:
		if ok and status == 200 and bool(data.get("ok", false)):
			data["source"] = "LIVE"
			if not data.has("updated_at"):
				data["updated_at"] = Time.get_datetime_string_from_system(true, false) + "Z"
			_leaderboard_cache[board_key] = data.duplicate(true)
			leaderboard_loaded.emit(board_key, data)
		else:
			var cached2: Dictionary = _leaderboard_cache.get(board_key, {}) as Dictionary
			if not cached2.is_empty():
				cached2["source"] = "CACHED"
				leaderboard_loaded.emit(board_key, cached2)
			else:
				var e_obj: Dictionary = data.get("error", {}) as Dictionary
				leaderboard_error.emit(board_key, str(e_obj.get("code", "NETWORK_ERROR")), str(e_obj.get("message", err_msg if not err_msg.is_empty() else "Could not reach leaderboard server.")))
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
			"display_name": str(prof.get("display_name", "OFFLINE EXPLORER")),
			"public_leaderboard_opt_in": is_public_leaderboard_opted_in(),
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
	if _offline_mode_forced or api_base_url.is_empty() or _auth_token.is_empty() or not can_use_online_features():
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
