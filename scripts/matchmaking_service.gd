extends Node
## Calls the Appwrite matchmaking Function. The server, not this client, selects opponents.
signal completed(ok: bool, message: String, opponent: Dictionary)
var endpoint := ""
var project_id := ""
var function_id := ""
var session_cookie := ""
var http: HTTPRequest

func _ready() -> void:
	http = HTTPRequest.new()
	http.timeout = 20.0
	add_child(http)
	http.request_completed.connect(_on_request_completed)

func configure(app_endpoint: String, app_project_id: String, app_function_id: String, cookie_value: String) -> void:
	endpoint = app_endpoint.trim_suffix("/")
	project_id = app_project_id.strip_edges()
	function_id = app_function_id.strip_edges()
	session_cookie = cookie_value

func find_opponent(town_hall_level: int) -> void:
	if endpoint.is_empty() or project_id.is_empty() or function_id.is_empty():
		completed.emit(false, "Configure the Appwrite matchmaking Function ID first.", {})
		return
	if session_cookie.is_empty():
		completed.emit(false, "Sign in before searching for an opponent.", {})
		return
	if http.get_http_client_status() == HTTPClient.STATUS_REQUESTING:
		completed.emit(false, "A matchmaking request is already running.", {})
		return
	var body := {
		"body": JSON.stringify({"townHallLevel": maxi(1, town_hall_level)}),
		"async": false,
		"path": "/matchmake",
		"method": "POST",
		"headers": {"Content-Type": "application/json"}
	}
	var headers := PackedStringArray([
		"Content-Type: application/json",
		"X-Appwrite-Project: %s" % project_id,
		"Cookie: a_session_%s=%s" % [project_id, session_cookie]
	])
	var error := http.request("%s/functions/%s/executions" % [endpoint, function_id.uri_encode()], headers, HTTPClient.METHOD_POST, JSON.stringify(body))
	if error != OK:
		completed.emit(false, "Could not start matchmaking request (%d)." % error)

func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS:
		completed.emit(false, "Network error while searching for an opponent.", {})
		return
	var response = JSON.parse_string(body.get_string_from_utf8())
	if response_code < 200 or response_code >= 300 or not (response is Dictionary):
		completed.emit(false, "Appwrite matchmaking request failed (HTTP %d)." % response_code, {})
		return
	var function_code := int(response.get("responseStatusCode", 0))
	var result_data = JSON.parse_string(str(response.get("responseBody", "{}")))
	if function_code < 200 or function_code >= 300:
		var message := str(result_data.get("message", "Matchmaking service returned HTTP %d." % function_code)) if result_data is Dictionary else "Matchmaking service failed."
		completed.emit(false, message, {})
		return
	if not (result_data is Dictionary) or not bool(result_data.get("matched", false)):
		completed.emit(true, "No suitable opponent found yet. Try again later.", {})
		return
	var opponent = result_data.get("opponent", {})
	if not (opponent is Dictionary):
		completed.emit(false, "Matchmaking service returned an invalid opponent.", {})
		return
	completed.emit(true, "Opponent found: %s" % str(opponent.get("playerName", "Chief")), opponent)
