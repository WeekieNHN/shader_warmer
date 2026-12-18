class_name ShaderLoadingScreen extends Control

@export var progress_bar: ProgressBar = null

# Update the progress bar
func update_progress_bar(value: int, total: int) -> void:
	# If no progress bar, ignore
	if progress_bar == null: return
	# Set the progress bar value
	progress_bar.value = (float(value) / float(total))
