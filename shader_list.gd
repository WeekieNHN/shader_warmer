@tool class_name ShaderList extends Resource

@export var canvas_shaders: Array[Shader]
@export var spatial_shaders: Array[Shader]
@export var materials: Array[Material]
@export var particles: Array[ParticleProcessMaterial]

enum ShaderType {THING_1, THING_2, ANOTHER_THING = -1}
var shader_dictionary: Dictionary[Variant, ShaderType] = {}

@export_tool_button("Build Shader List", "find_shaders_and_materials") var find_resources_action = find_shaders_and_materials

func length() -> int:
	return len(canvas_shaders) + len(spatial_shaders) + len(materials) + len(particles)

func find_shaders_and_materials () -> void:
	# Find all shaders in project
	# Add shader + shader type to dictionary for easy reference
	print("Find Shaders to precompile")
	pass
