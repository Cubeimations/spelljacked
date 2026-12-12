extends AnimatedSprite2D


var liquid_shader = preload("res://shaders/spell.gdshader")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	material.set_shader_parameter("angleI",%Pendulum.angle)
	material.set_shader_parameter("speed",(%Pendulum.angular_velocity+10)/(minf(%Pendulum.time_let+1,5.0)))
	
