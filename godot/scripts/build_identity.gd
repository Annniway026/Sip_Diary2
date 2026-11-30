extends RefCounted
## Identify the source or compiled runtime files exposed by the native project.
static var cached: Dictionary = {}

static func get_identity() -> Dictionary:
	if cached.is_empty():
		cached=compute()
	return cached

static func compute() -> Dictionary:
	var source=FileAccess.file_exists("res://project.godot")
	var project_path="res://project.godot" if source else "res://project.binary"
	var unknown={"hash":null,"basis":null}
	if not FileAccess.file_exists(project_path): return unknown
	var paths=[project_path]
	var folders=["scripts","scenes","data","assets"]
	if not source: folders.append_array([".godot/imported",".godot/exported"])
	for folder in folders:
		if not collect("res://"+folder,paths): return unknown
	paths.sort()
	var manifest=[Engine.get_version_info().get("hash","")]
	for path in paths:
		var digest=FileAccess.get_sha256(path)
		if digest=="": return unknown
		manifest.append([path,digest])
	var basis="native-source-manifest-v1" if source else "native-packed-manifest-v1"
	return {"hash":JSON.stringify(manifest).sha256_text(),"basis":basis}

static func collect(folder: String,paths: Array) -> bool:
	var previous_count=paths.size()
	for name in DirAccess.get_files_at(folder):
		if not name.begins_with("."): paths.append(folder+"/"+name)
	for name in DirAccess.get_directories_at(folder):
		if not name.begins_with("."): collect(folder+"/"+name,paths)
	return paths.size()>previous_count
