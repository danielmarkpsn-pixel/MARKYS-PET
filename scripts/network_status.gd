extends Node

# Public connection status only. This node has no reference to Pet or any save.
signal changed
const CONFIG_KEY := "encantics/network/api_base_url"
const PROTOCOL := 1
const TIMEOUT := 5.0
const MAX_BODY := 4096
var state := "unconfigured"
var request: HTTPRequest
var base_url := ""

func _ready() -> void:
	base_url = str(ProjectSettings.get_setting(CONFIG_KEY, "")).strip_edges()
	state = "idle" if valid_base(base_url) else "unconfigured"
	request = HTTPRequest.new()
	request.timeout = TIMEOUT
	request.body_size_limit = MAX_BODY
	request.max_redirects = 0
	request.use_threads = true
	add_child(request)
	request.request_completed.connect(_completed)

static func valid_base(url: String, test_mode := false) -> bool:
	var pattern := RegEx.new()
	# HTTPS only, no credentials, paths, fragments, query or custom ports.
	pattern.compile("^https://[a-zA-Z0-9]([a-zA-Z0-9.-]*[a-zA-Z0-9])?/$|^https://[a-zA-Z0-9]([a-zA-Z0-9.-]*[a-zA-Z0-9])?$")
	if pattern.search(url) != null: return true
	# Local transport fixtures only; cannot be activated via project settings.
	if test_mode and OS.is_debug_build() and DisplayServer.get_name() == "headless":
		pattern.compile("^http://127\\.0\\.0\\.1:[0-9]{1,5}$")
		return pattern.search(url) != null
	return false

func set_state(value: String) -> void:
	state = value
	changed.emit()

func check_connection(test_mode := false) -> bool:
	if state == "checking" or not is_instance_valid(request): return false
	if not valid_base(base_url, test_mode):
		set_state("unconfigured")
		return false
	set_state("checking")
	var error := request.request(base_url.trim_suffix("/") + "/v1/status", PackedStringArray(["Accept: application/json"]), HTTPClient.METHOD_GET)
	if error != OK:
		set_state("offline")
		return false
	return true

func cancel() -> void:
	if state == "checking":
		request.cancel_request()
		set_state("idle")

func _completed(result: int, code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
	if state != "checking": return
	set_state(classify_response(result, code, headers, body))

static func classify_response(result: int, code: int, headers: PackedStringArray, body: PackedByteArray) -> String:
	if result != HTTPRequest.RESULT_SUCCESS: return "offline"
	if code != 200 or body.size() > MAX_BODY: return "unavailable"
	var content_type := false
	for header in headers:
		if header.to_lower().begins_with("content-type:"):
			content_type = header.substr(13).strip_edges().split(";")[0].strip_edges().to_lower() == "application/json"
	if not content_type: return "unavailable"
	var data: Variant = JSON.parse_string(body.get_string_from_utf8())
	if not data is Dictionary or data.get("service") != "encantics": return "unavailable"
	var version: Variant = data.get("api_version")
	# JSON numbers may be float; strings and booleans are invalid.
	if not (version is int or version is float): return "unavailable"
	if version != PROTOCOL: return "incompatible"
	match data.get("status"):
		"ok": return "online"
		"maintenance": return "maintenance"
	return "unavailable"
