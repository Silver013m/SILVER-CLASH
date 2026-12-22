extends Node
## Appwrite REST adapter for SILVER CLASH.
## Configure the four public project identifiers below. Never put an API key in the game client.

signal completed(ok: bool, message: String, payload: Dictionary)

var endpoint := "https://cloud.appwrite.io/v1"
var project_id := ""
var database_id := ""
var collection_id := ""
var user_id := ""
var session_secret := ""
var player_name := ""
var http: HTTPRequest
var operation := ""
var pending_save_data: Dictionary = {}

func _ready() -> void:
	_load_settings()
	http = HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_request_completed)
	_load_session()

func configure(api_endpoint: String, app_project_id: String, app_database_id: String, app_collection_id: String) -> void:
	endpoint = api_endpoint.trim_suffix("/")
	project_id = app_project_id
	database_id = app_database_id
	collection_id = app_collection_id
	_save_settings()

func is_configured() -> bool:
	return endpoint.begins_with("https://") and not project_id.is_empty() and not database_id.is_empty() and not collection_id.is_empty()

func register_account(email: String, password: String, display_name: String) -> void:
	if not _ready_to_connect():
		return
	player_name = display_name.strip_edges()
	var body := {"userId": "unique()", "email": email.strip_edges(), "password": password, "name": player_name}
	_send("register", HTTPClient.METHOD_POST, "/account", body, false)

func login(email: String, password: String) -> void:
	if not _ready_to_connect():
		return
	_send("login", HTTPClient.METHOD_POST, "/account/sessions/email", {"email": email.strip_edges(), "password": password}, false)

func load_cloud_save() -> void:
	if not _ready_to_connect() or not _has_session():
		completed.emit(false, "Sign in before loading cloud save.", {})
		return
	_send("load_save", HTTPClient.METHOD_GET, _document_path(), {}, true)

func save_cloud_save(save_data: Dictionary) -> void:
	if not _ready_to_connect() or not _has_session():
		completed.emit(false, "Sign in before saving to cloud.", {})
		return
	pending_save_data = save_data.duplicate(true)
	var body := {
		"documentId": user_id,
		"data": {
			"playerName": player_name,
			"saveData": JSON.stringify(pending_save_data)
		},
		"permissions": ["read(\"user:%s\")" % user_id, "update(\"user:%s\")" % user_id]
	}
	_send("save_document", HTTPClient.METHOD_PUT, _document_path(), body, true)

func sign_out() -> void:
	if not _has_session():
		completed.emit(true, "No active session.", {})
		return
	_send("logout", HTTPClient.METHOD_DELETE, "/account/sessions/current", {}, true)

func _ready_to_connect() -> bool:
	if not is_configured():
		completed.emit(false, "Appwrite setup is incomplete. Configure endpoint, project, database and collection IDs.", {})
		return false
	return true

func _has_session() -> bool:
	return not user_id.is_empty() and not session_secret.is_empty()

func _document_path() -> String:
	return "/databases/%s/collections/%s/documents/%s" % [database_id.uri_encode(), collection_id.uri_encode(), user_id.uri_encode()]

func _send(action: String, method: int, path: String, body: Dictionary, authenticated: bool) -> void:
	if http.get_http_client_status() == HTTPClient.STATUS_REQUESTING:
		completed.emit(false, "Another network request is still running.", {})
		return
	operation = action
	var headers := PackedStringArray(["Content-Type: application/json", "X-Appwrite-Project: %s" % project_id])
	if authenticated and _has_session():
		headers.append("Cookie: a_session_%s=%s" % [project_id, session_secret])
	var payload := "" if body.is_empty() else JSON.stringify(body)
	var error := http.request(endpoint + path, headers, method, payload)
	if error != OK:
		completed.emit(false, "Could not start network request (%s)." % error, {})

func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	var parsed = JSON.parse_string(body.get_string_from_utf8())
	var data: Dictionary = parsed if parsed is Dictionary else {}
	if result != HTTPRequest.RESULT_SUCCESS:
		completed.emit(false, "Network connection failed.", {})
		return
	if operation == "register":
		if response_code >= 200 and response_code < 300:
			completed.emit(true, "Account created. Sign in with the same email and password.", data)
		else:
			completed.emit(false, _error_message(data, response_code), data)
		return
	if operation == "login":
		if response_code >= 200 and response_code < 300:
			user_id = str(data.get("userId", ""))
			session_secret = str(data.get("secret", ""))
			var returned_name := str(data.get("name", ""))
			if not returned_name.is_empty():
				player_name = returned_name
			if player_name.is_empty():
				player_name = "Chief"
			_save_session()
			completed.emit(true, "Signed in as %s." % player_name, data)
		else:
			completed.emit(false, _error_message(data, response_code), data)
		return
	if operation == "load_save":
		if response_code >= 200 and response_code < 300:
			var cloud_data = JSON.parse_string(str(data.get("data", {}).get("saveData", "{}")))
			completed.emit(true, "Cloud save loaded.", cloud_data if cloud_data is Dictionary else {})
		elif response_code == 404:
			completed.emit(true, "No cloud save exists yet. A new one can be uploaded.", {})
		else:
			completed.emit(false, _error_message(data, response_code), data)
		return
	if operation == "save_document":
		if response_code >= 200 and response_code < 300:
			completed.emit(true, "Village saved to Appwrite cloud.", data)
		elif response_code == 404:
			operation = "create_document"
			var create_body := {
				"documentId": user_id,
				"data": {"playerName": player_name, "saveData": JSON.stringify(pending_save_data)},
				"permissions": ["read(\"user:%s\")" % user_id, "update(\"user:%s\")" % user_id]
			}
			_send("create_document", HTTPClient.METHOD_POST, "/databases/%s/collections/%s/documents" % [database_id.uri_encode(), collection_id.uri_encode()], create_body, true)
		else:
			completed.emit(false, _error_message(data, response_code), data)
		return
	if operation == "create_document":
		if response_code >= 200 and response_code < 300:
			completed.emit(true, "First cloud save created successfully.", data)
		else:
			completed.emit(false, _error_message(data, response_code), data)
		return
	if operation == "logout":
		if response_code >= 200 and response_code < 300:
			user_id = ""
			session_secret = ""
			player_name = ""
			_save_session()
			completed.emit(true, "Signed out.", {})
		else:
			completed.emit(false, _error_message(data, response_code), data)

func _error_message(data: Dictionary, code: int) -> String:
	return str(data.get("message", "Appwrite returned HTTP %d." % code))

func _save_session() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("session", "user_id", user_id)
	cfg.set_value("session", "secret", session_secret)
	cfg.set_value("session", "player_name", player_name)
	cfg.save("user://silver_clash_session.cfg")

func _load_session() -> void:
	var cfg := ConfigFile.new()
	if cfg.load("user://silver_clash_session.cfg") == OK:
		user_id = str(cfg.get_value("session", "user_id", ""))
		session_secret = str(cfg.get_value("session", "secret", ""))
		player_name = str(cfg.get_value("session", "player_name", ""))

func _save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("appwrite", "endpoint", endpoint)
	cfg.set_value("appwrite", "project_id", project_id)
	cfg.set_value("appwrite", "database_id", database_id)
	cfg.set_value("appwrite", "collection_id", collection_id)
	cfg.save("user://silver_clash_appwrite.cfg")

func _load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load("user://silver_clash_appwrite.cfg") == OK:
		endpoint = str(cfg.get_value("appwrite", "endpoint", endpoint))
		project_id = str(cfg.get_value("appwrite", "project_id", ""))
		database_id = str(cfg.get_value("appwrite", "database_id", ""))
		collection_id = str(cfg.get_value("appwrite", "collection_id", ""))
