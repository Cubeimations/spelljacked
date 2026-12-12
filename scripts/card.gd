extends Control

@onready var rank_text = $vals/Rank
@onready var suit_text = $vals/Suit
@onready var value_text = $vals/Value
@onready var suit_scene = preload("res://scenes/animated_sprite_2d.tscn")
var index = -1
var player = ""
var data = {}

var potion_colliding = false
var show = false

var instance = NumberToWords.new()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Signalbus.update_card.connect(update)
	Signalbus.use_potion.connect(_use_potion)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	if data["rank"] == "ace":
		$card_front/ace.play(data["suit"])
	if show:
		$card_back.play("front")
		$card_front.show()
		
	else:
		$card_back.play("back")
		$card_front.hide()
		
	if Global.swap_indexes.size() == 1:
		if Global.swap_indexes[0]["player"] != player:
			$swap.show()
		else:
			$swap.hide()
	else:
		$swap.hide()
		
func setup(card_data, Gindex, Gowner) -> void:
	index = Gindex
	player = Gowner
	data = card_data
	value_text.text = "Value: " + str(card_data["value"])
	suit_text.text = "Suit: " + card_data["suit"]
	rank_text.text = str(card_data["value"])#
	$vals/Rank2.text = str(card_data["value"])#
	$Panel2/Label2.text = card_data["name"]
	if card_data["rank"] == "ace":
		rank_text.text = "A"
		$vals/Rank2.text = "A"
	if card_data["rank"] == "jack":
		rank_text.text = "J"
		$vals/Rank2.text = "J"
	if card_data["rank"] == "queen":
		rank_text.text = "Q"
		$vals/Rank2.text = "Q"
	if card_data["rank"] == "king":
		rank_text.text = "K"
		$vals/Rank2.text = "K"
	
	update_display(card_data)
		
	if card_data["show"]:
		$vals.show()
		show = true
	else:
		$vals.hide()
		show = false

func update(deck, Gindex, Gowner):
	if Gowner != player:
		return
	if Gindex != index:
		return
	
	var card_data = deck[Gindex]
	$vals/Rank2.text = str(card_data["value"])#
	$Panel2/Label2.text = card_data["name"]
	if card_data["rank"] == "ace":
		rank_text.text = "A"
		$vals/Rank2.text = "A"
	if card_data["rank"] == "jack":
		rank_text.text = "J"
		$vals/Rank2.text = "J"
	if card_data["rank"] == "queen":
		rank_text.text = "Q"
		$vals/Rank2.text = "Q"
	if card_data["rank"] == "king":
		rank_text.text = "K"
		$vals/Rank2.text = "K"
	
	if card_data["show"]:
		$vals.show()
		show = true
	else:
		$vals.hide()
		show = false
		
	update_display(card_data)
				


func _use_potion(target, effect) -> void:
	print(Global.most_recent_collided)
	if target != self:
		return
	
	print("hi")	
	var card_data = data
	if player == "pl" and effect == "up3":
		data["value"] += 3
		data["name"] = instance.to_words(data["value"]) + " of " + data["suit"]
		value_text.text = "Value: " + str(card_data["value"])
		suit_text.text = "Suit: " + card_data["suit"]
		rank_text.text = str(card_data["value"])#
		$vals/Rank2.text = str(card_data["value"])#
		$Panel2/Label2.text = card_data["name"]
		if card_data["rank"] == "ace":
			rank_text.text = "A"
			$vals/Rank2.text = "A"
		if card_data["rank"] == "jack":
			rank_text.text = "J"
			$vals/Rank2.text = "J"
		if card_data["rank"] == "queen":
			rank_text.text = "Q"
			$vals/Rank2.text = "Q"
		if card_data["rank"] == "king":
			rank_text.text = "K"
			$vals/Rank2.text = "K"
		
		update_display(card_data)
		Signalbus.refresh_totals.emit()
		
	if player == "op" and effect == "up3":
		data["value"] += 3
		data["name"] = instance.to_words(data["value"]) + " of " + data["suit"]
		value_text.text = "Value: " + str(card_data["value"])
		suit_text.text = "Suit: " + card_data["suit"]
		rank_text.text = str(card_data["value"])#
		$vals/Rank2.text = str(card_data["value"])#
		$Panel2/Label2.text = card_data["name"]
		if card_data["rank"] == "ace":
			rank_text.text = "A"
			$vals/Rank2.text = "A"
		if card_data["rank"] == "jack":
			rank_text.text = "J"
			$vals/Rank2.text = "J"
		if card_data["rank"] == "queen":
			rank_text.text = "Q"
			$vals/Rank2.text = "Q"
		if card_data["rank"] == "king":
			rank_text.text = "K"
			$vals/Rank2.text = "K"
		
		update_display(card_data)
		Signalbus.refresh_totals.emit()
	
	if player == "pl" and effect == "pam":
		Signalbus.delete_card.emit(index, player)
		queue_free()
	
	if player == "pl" and effect == "sws":
		Global.swap_indexes.append({"player":"pl","index":index})
		Signalbus.refresh_totals.emit()
	
	if player == "pl" and effect == "do3":
		data["value"] -= 3
		
		if data["value"] == 1:
			data["value"] = 11
			data["rank"] = "ace"
			card_data["value"] = 11
			card_data["rank"] = "ace"
			$card_front/GridC.hide()
			
		data["name"] = instance.to_words(data["value"]) + " of " + data["suit"]
		value_text.text = "Value: " + str(card_data["value"])
		suit_text.text = "Suit: " + card_data["suit"]
		rank_text.text = str(card_data["value"])#
		$vals/Rank2.text = str(card_data["value"])#
		$Panel2/Label2.text = card_data["name"]
		if card_data["rank"] == "ace":
			rank_text.text = "A"
			$vals/Rank2.text = "A"
		if card_data["rank"] == "jack":
			rank_text.text = "J"
			$vals/Rank2.text = "J"
		if card_data["rank"] == "queen":
			rank_text.text = "Q"
			$vals/Rank2.text = "Q"
		if card_data["rank"] == "king":
			rank_text.text = "K"
			$vals/Rank2.text = "K"
		
		update_display(card_data)
		Signalbus.refresh_totals.emit()
		
	if player == "op" and effect == "do3":
		data["value"] -= 3
		
		if data["value"] == 1:
			data["value"] = 11
			data["rank"] = "ace"
			card_data["value"] = 11
			card_data["rank"] = "ace"
			
		data["name"] = instance.to_words(data["value"]) + " of " + data["suit"]
		value_text.text = "Value: " + str(card_data["value"])
		suit_text.text = "Suit: " + card_data["suit"]
		rank_text.text = str(card_data["value"])#
		$vals/Rank2.text = str(card_data["value"])#
		$Panel2/Label2.text = card_data["name"]
		if card_data["rank"] == "ace":
			rank_text.text = "A"
			$vals/Rank2.text = "A"
		if card_data["rank"] == "jack":
			rank_text.text = "J"
			$vals/Rank2.text = "J"
		if card_data["rank"] == "queen":
			rank_text.text = "Q"
			$vals/Rank2.text = "Q"
		if card_data["rank"] == "king":
			rank_text.text = "K"
			$vals/Rank2.text = "K"
		
		update_display(card_data)
		Signalbus.refresh_totals.emit()
			
func _on_panel_mouse_entered() -> void:
	if show:
		$Panel2.show()


func _on_panel_mouse_exited() -> void:
	if show:
		$Panel2.hide()


func _on_swap_pressed() -> void:
	Global.swap_indexes.append({"player":"pl","index":index})

func update_display(card_data):
		if card_data["rank"] in Global.face_cards:
			$card_front/face.play(card_data["rank"])
		
		if card_data["rank"] == "ace":
			$card_front/ace.play(card_data["suit"])
		
		if !card_data["rank"] in Global.face_cards:
			$card_front/GridC.columns = min((card_data["value"] /3)+1,3)
			if card_data["value"] >= 11:
				$card_front/GridC.add_theme_constant_override("v_separation",50-card_data["value"]*2)
			$card_front/GridC.position.x = 27 - min((card_data["value"] /3)+1,3)*25
			for child in $card_front/GridC.get_children():
				child.queue_free()
			
			for i in range(card_data["value"]):
				if $card_front/GridC:
					var card_s = suit_scene.instantiate()
					$card_front/GridC.add_child(card_s)
					card_s.type = card_data["suit"]
