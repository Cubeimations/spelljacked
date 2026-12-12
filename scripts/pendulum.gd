extends Node2D


@export var pivot_point:Vector2

@export var end_position: Vector2

var angle:float = 0

@export var gravity = 981
@export var damping = 0.99

@onready var streamer =  $AudioStreamPlayer2D
var slosh = preload("res://audio/freesound_community-water-bottle-sloshing-80559.mp3")

var angular_velocity = 0
var angular_acceleration = 0
var length = 0
var mass = 1
var dragging = false
var mouse_acelleration = 0
var time_let = 5.0

var mouse_position = Vector2.ZERO
var prev_mouse_velocity = Vector2(0,0)
var click_offset = Vector2(0,0)

var initial_offset = position

func set_up_pendulum(start_point, end_point):
	$Button.position = start_point
	end_position = end_point
	pivot_point = start_point
	length = pivot_point.distance_to(end_position)
	var offset = end_position - pivot_point
	angle = Vector2.DOWN.angle_to(offset)
	angular_velocity = 0
	angular_acceleration = 0
	damping = 0.995 
	
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_up_pendulum(pivot_point,end_position)
	streamer.stream = slosh
	streamer.play()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	angular_acceleration = (-1*gravity / length) * sin(angle)
	angular_velocity += angular_acceleration* delta
	streamer.volume_db = -30 + min(abs(angular_velocity*30),33)
	angular_velocity*= damping
	angle += angular_velocity * delta
	
	time_let += delta
	
	if dragging:
		var new_mouse_position = Global.button_position
		global_position = new_mouse_position - initial_offset
		var mouse_velocity = (new_mouse_position-mouse_position )/delta
		
		mouse_acelleration = (mouse_velocity-prev_mouse_velocity)/delta
		mouse_acelleration.x = clamp(mouse_acelleration.x,-5000,5000)
		mouse_acelleration.y = clamp(mouse_acelleration.y,-5000,5000)
		
		add_force((-1*mouse_acelleration.x*cos(angle)+mouse_acelleration.y*sin(angle))/length*delta/2)
		mouse_position = new_mouse_position
		prev_mouse_velocity = mouse_velocity

	end_position = pivot_point + Vector2(sin(angle)*length,cos(angle)*length)
	queue_redraw()
	
	
func add_force(force):
	angular_velocity += force / (mass)


func _draw() -> void:
	pass
	#draw_line(pivot_point,end_position, Color(0.91, 0.376, 0.337, 1.0))
	#draw_circle(end_position,10, Color(0.91, 0.376, 0.337, 1.0))


func _on_button_button_down() -> void:
	dragging = true
	time_let = 0
	prev_mouse_velocity = Vector2(0,0)
	click_offset = get_parent().get_local_mouse_position()-$Button.position
	mouse_position =  get_parent().get_local_mouse_position()-pivot_point - click_offset
	



func _on_button_button_up() -> void:
	dragging = false
	click_offset = get_parent().get_local_mouse_position()-$Button.position
