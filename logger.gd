extends Node
class_name GameLoggerClass

var log_file_path: String = "res://game_debug.log"
var _file: FileAccess

func _ready() -> void:
	_file = FileAccess.open(log_file_path, FileAccess.WRITE)
	if _file:
		info("Logger initialized. Logging to: " + ProjectSettings.globalize_path(log_file_path))
	else:
		push_error("Failed to open log file at " + log_file_path)

func info(message: String) -> void:
	var time: String = Time.get_datetime_string_from_system()
	var log_str: String = "[INFO] [%s] %s" % [time, message]
	print(log_str)
	if _file:
		_file.store_line(log_str)
		_file.flush()

func warn(message: String) -> void:
	var time: String = Time.get_datetime_string_from_system()
	var log_str: String = "[WARN] [%s] %s" % [time, message]
	push_warning(log_str)
	if _file:
		_file.store_line(log_str)
		_file.flush()

func error(message: String) -> void:
	var time: String = Time.get_datetime_string_from_system()
	var log_str: String = "[ERROR] [%s] %s" % [time, message]
	push_error(log_str)
	if _file:
		_file.store_line(log_str)
		_file.flush()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		if _file:
			info("Logger shutting down.")
			_file.close()
