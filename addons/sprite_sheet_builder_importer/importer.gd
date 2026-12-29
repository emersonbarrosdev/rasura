@tool
extends RefCounted

## Reads a Sprite Sheet Builder atlas and writes an editable SpriteFrames resource.
## It deliberately uses an editor action instead of claiming every JSON file as
## an EditorImportPlugin, which would interfere with unrelated project data.


static func import_atlas(
	metadata_path: String,
	animation_name: String = "default",
	fps: float = 12.0,
	loop: bool = true,
	output_path: String = ""
) -> Dictionary:
	if not metadata_path.begins_with("res://"):
		return _fail("The atlas must be inside the Godot project.")
	if animation_name.strip_edges().is_empty():
		return _fail("Enter an animation name.")
	if not is_finite(fps) or fps <= 0.0:
		return _fail("Frames per second must be greater than zero.")
	if not FileAccess.file_exists(metadata_path):
		return _fail("Atlas metadata file not found.")

	var extension := metadata_path.get_extension().to_lower()
	var atlas: Dictionary
	if extension == "json":
		atlas = _parse_json(metadata_path)
	elif extension == "xml":
		atlas = _parse_xml(metadata_path)
	else:
		return _fail("Choose a .json or .xml atlas.")
	if atlas.has("error"):
		return atlas

	var image_name: String = atlas.image
	if image_name != image_name.get_file() or image_name.get_extension().to_lower() != "png":
		return _fail("The atlas image must be a PNG in the same folder as the metadata.")
	var image_path := metadata_path.get_base_dir().path_join(image_name)
	if not FileAccess.file_exists(image_path):
		return _fail("PNG not found beside the atlas: " + image_name)
	var texture := ResourceLoader.load(image_path, "Texture2D") as Texture2D
	if texture == null:
		return _fail("Godot could not load the PNG. Wait for the FileSystem import to finish and try again.")

	var frames: Array = atlas.frames
	if frames.is_empty():
		return _fail("The atlas has no frames.")
	var sprite_frames := SpriteFrames.new()
	if animation_name != "default":
		sprite_frames.remove_animation("default")
		sprite_frames.add_animation(animation_name)
	else:
		sprite_frames.clear("default")
	sprite_frames.set_animation_speed(animation_name, fps)
	sprite_frames.set_animation_loop(animation_name, loop)
	for frame in frames:
		var rect: Rect2i = frame.rect
		if rect.position.x < 0 or rect.position.y < 0 or rect.size.x < 1 or rect.size.y < 1:
			return _fail("Frame '%s' has invalid coordinates." % frame.name)
		if rect.end.x > texture.get_width() or rect.end.y > texture.get_height():
			return _fail("Frame '%s' extends past the PNG boundary." % frame.name)
		var region := AtlasTexture.new()
		region.atlas = texture
		region.region = Rect2(rect)
		region.filter_clip = true
		sprite_frames.add_frame(animation_name, region)

	var destination := output_path
	if destination.is_empty():
		destination = metadata_path.get_basename() + ".sprite_frames.tres"
	if not destination.begins_with("res://") or destination.get_extension().to_lower() != "tres":
		return _fail("Output must be a .tres file inside the project.")
	if FileAccess.file_exists(destination):
		return _fail("Output already exists: %s. Move or rename it before importing again." % destination)
	var save_error := ResourceSaver.save(sprite_frames, destination)
	if save_error != OK:
		return _fail("Godot could not save the SpriteFrames resource (error %d)." % save_error)
	return {"ok": true, "path": destination, "frame_count": frames.size()}


static func _parse_json(path: String) -> Dictionary:
	var parser := JSON.new()
	var parse_error := parser.parse(FileAccess.get_file_as_string(path))
	if parse_error != OK or not parser.data is Dictionary:
		return _fail("Invalid JSON atlas.")
	var data: Dictionary = parser.data
	if not data.get("meta") is Dictionary or not data.get("frames") is Dictionary:
		return _fail("Expected Sprite Sheet Builder JSON with meta and frames objects.")
	var image = data.meta.get("image")
	if not image is String or image.is_empty():
		return _fail("JSON meta.image is missing.")
	var frames: Array = []
	for name in data.frames:
		var item = data.frames[name]
		if not item is Dictionary or not item.get("frame") is Dictionary:
			return _fail("Frame '%s' has no rectangle." % name)
		if item.get("rotated", false) or item.get("trimmed", false):
			return _fail("Rotated or trimmed frame '%s' is unsupported." % name)
		var parsed := _rectangle(item.frame, str(name))
		if parsed.has("error"):
			return parsed
		frames.append({"name": str(name), "rect": parsed.rect})
	return {"image": image, "frames": frames}


static func _parse_xml(path: String) -> Dictionary:
	var parser := XMLParser.new()
	if parser.open(path) != OK:
		return _fail("Invalid XML atlas.")
	var image := ""
	var frames: Array = []
	var root_closed := false
	var read_error := parser.read()
	while read_error == OK:
		if parser.get_node_type() == XMLParser.NODE_ELEMENT_END and parser.get_node_name() == "TextureAtlas":
			root_closed = true
		if parser.get_node_type() != XMLParser.NODE_ELEMENT:
			read_error = parser.read()
			continue
		if parser.get_node_name() == "TextureAtlas":
			image = parser.get_named_attribute_value_safe("imagePath")
		elif parser.get_node_name() == "SubTexture":
			var name := parser.get_named_attribute_value_safe("name")
			if name.is_empty():
				return _fail("A SubTexture has no name.")
			var rect_data := {
				"x": parser.get_named_attribute_value_safe("x"),
				"y": parser.get_named_attribute_value_safe("y"),
				"w": parser.get_named_attribute_value_safe("width"),
				"h": parser.get_named_attribute_value_safe("height"),
			}
			var parsed := _rectangle(rect_data, name)
			if parsed.has("error"):
				return parsed
			frames.append({"name": name, "rect": parsed.rect})
		read_error = parser.read()
	if read_error != ERR_FILE_EOF:
		return _fail("Invalid XML atlas.")
	if not root_closed:
		return _fail("XML TextureAtlas is incomplete.")
	if image.is_empty():
		return _fail("XML TextureAtlas imagePath is missing.")
	return {"image": image, "frames": frames}


static func _rectangle(data: Dictionary, name: String) -> Dictionary:
	for key in ["x", "y", "w", "h"]:
		if not data.has(key):
			return _fail("Frame '%s' has an invalid %s coordinate." % [name, key])
		var value = data[key]
		if value is String:
			if not value.is_valid_int():
				return _fail("Frame '%s' has an invalid %s coordinate." % [name, key])
		elif (value is int or value is float) and is_finite(float(value)):
			if floor(float(value)) != float(value):
				return _fail("Frame '%s' has an invalid %s coordinate." % [name, key])
		else:
			return _fail("Frame '%s' has an invalid %s coordinate." % [name, key])
	return {"rect": Rect2i(
		int(data.x), int(data.y), int(data.w), int(data.h)
	)}


static func _fail(message: String) -> Dictionary:
	return {"ok": false, "error": message}
