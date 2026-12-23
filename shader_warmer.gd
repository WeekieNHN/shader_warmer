extends Node

signal warmup_started
signal warmup_ended

@onready var spatial_mesh: MeshInstance3D = $Spatial
@onready var canvas_texture: TextureRect = $Control
@onready var particles: GPUParticles3D = $Particles


@onready var loading_screen_parent: CanvasLayer = $LoadingScreenParent
var shader_loading_screen_scene
var shader_loading_screen: ShaderLoadingScreen = null
var shader_list: ShaderList = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Skip if no shader list specified
	if ProjectSettings.get_setting("addons/shader_warmer/shader_list_path") == null: 
		print("ShaderWarmer: No Shader List Path specified in Project Settings, skipping.")
		stop_warmer()
		return
	# Load shader list from from project settings
	shader_list = load(ProjectSettings.get_setting("addons/shader_warmer/shader_list_path"))
	# Grab Loading Screen from project settings if specified
	if ProjectSettings.get_setting("addons/shader_warmer/loading_screen_path") == null:
		print("ShaderWarmer: No loading screen specified in project settings. Bad Idea.")
	else:
		shader_loading_screen_scene = load(ProjectSettings.get_setting("addons/shader_warmer/loading_screen_path")) as PackedScene 
	# Let the loading UI draw at least one frame first so the screen isn't blank
	await get_tree().process_frame
	await get_tree().process_frame
	# Call start_warmer once _ready() is done
	call_deferred("start_warmer")

func start_warmer() -> void:
	# Emit signal to tell other things to pause
	warmup_started.emit()
	# Create loading screen
	if shader_loading_screen_scene:
		shader_loading_screen = shader_loading_screen_scene.instantiate()
		loading_screen_parent.add_child(shader_loading_screen)
		shader_loading_screen.show()
	else: print("oop")
	# Pause the tree and show the loading screen
	get_tree().paused = true
	# Run the shader warmer
	shader_warmer()

func stop_warmer() -> void:
	# Unpause the tree
	get_tree().paused = false
	# Hide the loading screen and queue it to be destroyed
	if shader_loading_screen:
		shader_loading_screen.hide()
		shader_loading_screen.queue_free()
	# Emit signal to tell other things to unpause
	warmup_ended.emit()
	# Destroy ourselves
	queue_free()

func shader_warmer() -> void:
	# Start a count for the progress bar
	var warmed: int = 0
	# Go through all the spatial shaders
	for spatial in shader_list.spatial_shaders:
		# Increment warmed
		warmed += 1
		# Warm the shader through a material
		var mat = ShaderMaterial.new()
		mat.shader = spatial
		spatial_mesh.material_override = mat
		await get_tree().create_timer(0.2).timeout
		# Increment progress bar
		shader_loading_screen.update_progress_bar(warmed, shader_list.length())
	# Remove material from spatial mesh
	spatial_mesh.material_override = null
	
	# Run all of the canvas shaders
	for canvas in shader_list.canvas_shaders:
		# Increment warmed
		warmed += 1
		var mat = ShaderMaterial.new()
		mat.shader = canvas
		canvas_texture.material = mat
		# Increment progress bar
		shader_loading_screen.update_progress_bar(warmed, shader_list.length())
		await get_tree().create_timer(0.2).timeout
	# Remove material from canvas mesh
	canvas_texture.material = null
	
	# Run all of the shader materials
	for material in shader_list.materials:
		# Increment warmed
		warmed += 1
		spatial_mesh.material_override = material
		await get_tree().create_timer(0.2).timeout
		# Increment progress bar
		shader_loading_screen.update_progress_bar(warmed, shader_list.length())
	# Remove material from spatial mesh
	spatial_mesh.material_override = null
	
	# Run all of the shader particles
	for particle in shader_list.particles:
		# Increment warmed
		warmed += 1
		
		particles.process_material = particle
		particles.draw_passes = 1
		particles.draw_pass_1 = QuadMesh.new()
		particles.emitting = true
		
		await get_tree().create_timer(0.2).timeout
		particles.emitting = false
		# Increment progress bar
		shader_loading_screen.update_progress_bar(warmed, shader_list.length())
	# Remove material from spatial mesh
	spatial_mesh.material_override = null
	
	# stop the warmer (release the pause)
	stop_warmer()
