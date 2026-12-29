@tool
extends VBoxContainer

const Importer = preload("importer.gd")

var _metadata_path := ""
var _path_label: Label
var _animation_name: LineEdit
var _fps: SpinBox
var _loop: CheckBox
var _status: Label
var _file_dialog: EditorFileDialog


func _ready() -> void:
	custom_minimum_size = Vector2(240, 0)
	add_theme_constant_override("separation", 8)

	var heading := Label.new()
	heading.text = "Sprite Sheet Builder"
	heading.add_theme_font_size_override("font_size", 17)
	add_child(heading)

	var help := Label.new()
	help.text = "Copy the exported PNG and JSON or XML into this project, then select the metadata file."
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(help)

	var select_button := Button.new()
	select_button.text = "Choose JSON or XML…"
	select_button.pressed.connect(_choose_file)
	add_child(select_button)

	_path_label = Label.new()
	_path_label.text = "No atlas selected"
	_path_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_path_label)

	var name_label := Label.new()
	name_label.text = "Animation name"
	add_child(name_label)
	_animation_name = LineEdit.new()
	_animation_name.text = "default"
	_animation_name.placeholder_text = "default"
	add_child(_animation_name)

	var speed_label := Label.new()
	speed_label.text = "Frames per second"
	add_child(speed_label)
	_fps = SpinBox.new()
	_fps.min_value = 1
	_fps.max_value = 120
	_fps.step = 1
	_fps.value = 12
	add_child(_fps)

	_loop = CheckBox.new()
	_loop.text = "Loop animation"
	_loop.button_pressed = true
	add_child(_loop)

	var import_button := Button.new()
	import_button.text = "Create SpriteFrames"
	import_button.pressed.connect(_import)
	add_child(import_button)

	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_status)

	_file_dialog = EditorFileDialog.new()
	_file_dialog.access = EditorFileDialog.ACCESS_RESOURCES
	_file_dialog.file_mode = EditorFileDialog.FILE_MODE_OPEN_FILE
	_file_dialog.add_filter("*.json, *.xml", "Sprite atlas metadata")
	_file_dialog.file_selected.connect(_file_selected)
	add_child(_file_dialog)


func _choose_file() -> void:
	_file_dialog.popup_centered_ratio(0.65)


func _file_selected(path: String) -> void:
	_metadata_path = path
	_path_label.text = path
	_status.text = ""


func _import() -> void:
	if _metadata_path.is_empty():
		_status.text = "Choose a JSON or XML atlas first."
		return
	var result: Dictionary = Importer.import_atlas(
		_metadata_path, _animation_name.text, _fps.value, _loop.button_pressed
	)
	if result.ok:
		_status.text = "Created %s (%d frames)." % [result.path, result.frame_count]
		EditorInterface.get_resource_filesystem().scan()
	else:
		_status.text = "Import failed: " + result.error
