extends Control

var dragging: bool = false
var drag_offset: Vector2 = Vector2.ZERO
var show_desc = false
var area_colliding = false

var colliding_areas = []

var potion_type = "up3"
var potion_description = ""

var uses_left = 3
var maximum_uses = 3
var max_filled = 0.7
var spawn_point = Vector2(0,0)
var player_owned = true
var potion_name = "3 Up Brew"
var potion_desc = "Gives a non-face card +3 value."
var index = -1

var on_area = false

var affect_others = ["up3","pam","sws","do3"]
func _ready():
	spawn_point = global_position
	$Node2D/liquid.material.set_shader_parameter("filled",(uses_left/maximum_uses)*max_filled)
	
	
func _process(_delta: float) -> void:
	$Node2D/Bottle.play(potion_type)
	$Node2D/liquid.play(potion_type)
	$Panel/Label2.text = potion_name
	$Panel/Label.text = potion_desc
	$Panel/Label3.text = "Uses: " + str(uses_left) + "/" + str(maximum_uses)
	%Pendulum.pivot_point = $Node2D/Bottle.position
	var filled_perc = (float(uses_left)/float(maximum_uses))*float(max_filled)
	$Node2D/liquid.material.set_shader_parameter("filled",filled_perc)
	
	if dragging:
		global_position = get_global_mouse_position() - drag_offset
		Global.button_position = $Button.global_position- drag_offset
	
	if show_desc and !dragging:
		$Panel.show()
	else:
		$Panel.hide()
		
func _on_button_button_down() -> void:
	if player_owned and Global.phase != "bet" and !Global.player_stuck:
		dragging = true
		%Pendulum.dragging = true
		Global.current_potion_holding = potion_type
		drag_offset = get_global_mouse_position() - global_position

func _on_button_button_up() -> void:
	if !dragging:
		return
	%Pendulum.dragging = false
	dragging = false
	

	if potion_type in affect_others:
		Global.swap_indexes = []
		
		if Global.most_recent_collided != null:
			if Global.most_recent_collided.player != "pl":
				Global.current_potion_holding = ""
				Global.most_recent_collided = null
				Signalbus.refresh_potions.emit()
				return
		
			if potion_type == "up3" and Global.most_recent_collided.data["rank"] in Global.face_cards:
					Global.current_potion_holding = ""
					Global.most_recent_collided = null
					Signalbus.refresh_potions.emit()
					return
			
				
			if potion_type == "do3" and (Global.most_recent_collided.data["rank"] in Global.face_cards or Global.most_recent_collided.data["value"] <= 3):
					Global.current_potion_holding = ""
					Global.most_recent_collided = null
					Signalbus.refresh_potions.emit()
					return
						
		if Global.most_recent_collided != null:
			Global.player_potions[index]["uses_left"] -= 1
			Signalbus.use_potion.emit(Global.most_recent_collided, Global.current_potion_holding)
			
			
			#global_position = spawn_point
			
			if Global.player_potions[index]["uses_left"] <= 0:
				print("gone")
				Global.player_potions.pop_at(index)
				queue_free()
				
			Global.most_recent_collided = null
			Global.current_potion_holding = ""
			global_position = spawn_point
		else:
			Signalbus.refresh_potions.emit()
	else:
		if !on_area:
			if potion_type == "fos":
				Global.player_potions[index]["uses_left"] -= 1
				Signalbus.fortune.emit(3)
				Signalbus.refresh_totals.emit()
			
			if potion_type == "gab":
				Global.player_potions[index]["uses_left"] -= 1
				Signalbus.gambler_brew.emit("pl")
				Signalbus.refresh_totals.emit()
			
			if potion_type == "fod":
				Global.player_potions[index]["uses_left"] -= 1
				Signalbus.force_draw.emit()
				Signalbus.refresh_totals.emit()
						
			if Global.player_potions[index]["uses_left"] <= 0:
				print("gone")
				Global.player_potions.pop_at(index)
				queue_free()
		Signalbus.refresh_potions.emit()
		
		Global.most_recent_collided = null
		Global.current_potion_holding = ""
	
		
func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.name == "card":
		Global.most_recent_collided = area.get_parent()
	if area.name == "spell_area":
		on_area = true

func _on_area_2d_area_exited(area: Area2D) -> void:
	Global.most_recent_collided = null
	var overlapping_areas = $spell.get_overlapping_areas()
	for areas in overlapping_areas:
		if areas.name == "card":
			Global.most_recent_collided = areas.get_parent()
	if area.name == "spell_area":
		on_area = false


func _on_button_mouse_entered() -> void:
	show_desc = true


func _on_button_mouse_exited() -> void:
	show_desc = false
