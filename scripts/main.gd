extends Node2D

var deck = []

var opponent_hand = []
var player_hand = []

var player_bust = false
var opponent_bust = false

var player_stick = false
var opponent_stick = false

var maximum = 21

var player_total = 0
var opponent_total = 0

var phase = "player"

var card_scene = preload("res://scenes/card.tscn")
var spell_scene = preload("res://scenes/spell.tscn")

var just_finished = false

var round_over = false

@onready var opponent_grid = $game/ScrollContainer/opponent_grid
@onready var player_grid = $game/ScrollContainer2/player_grid
@onready var temp_grid = %temp_grid
@onready var price_edit = $bet/LineEdit
@onready var error_label = $bet/error_label

var instance = NumberToWords.new()

@onready var song_player: AudioStreamPlayer2D = $AudioStreamPlayer2D
@onready var sfx = $sfx

var drawsfx = preload("res://audio/freesound_community-card-sounds-35956.mp3")
var song = preload("res://audio/bank_background.mp3.mp3")
var already_drawn = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	song_player.stream = song
	song_player.play()
	$sidebar/opponent.play("opponent"+str(randi_range(1,3)))
	Signalbus.refresh_totals.connect(_on_recalculate_totals)
	Signalbus.fortune.connect(_fortune)
	Signalbus.delete_card.connect(delete_card)
	Signalbus.refresh_potions.connect(spawn_potions)
	Signalbus.gambler_brew.connect(gambler_brew)
	Signalbus.win.connect(force_win)
	Signalbus.force_draw.connect(force_draw)
	_setup()

func _setup():
	player_bust = false
	opponent_bust = false
	player_stick = false
	Global.player_stuck = false
	opponent_stick = false
	just_finished = false
	round_over = false
	already_drawn = false
	phase = "player"
	
	player_total = 0
	opponent_total = 0
	Global.swap_indexes = []
	
	%player_total.remove_theme_color_override("font_color")
	$sidebar/Player_buttons/stick.show()
	$sidebar/Player_buttons/twist.show()
	%op_stuck.hide()
	%pl_stuck.hide()
	$game/action_ui.hide()
	for child in %temp_grid.get_children():
		child.queue_free()

	deck = Global.refresh_deck()
	opponent_hand = []
	player_hand = []
	add_cards(opponent_hand, 2, opponent_grid, "op")
	add_cards(player_hand, 2, player_grid, "pl")
	refresh_all_cards()
	spawn_potions()
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	$bet/Label2.text = "Minimum Bet: £" + str(Global.minimum_bet)
	$sidebar/opponent_sidebar/op_money.text = "Money: £"+str(Global.opponent_money)
	
	if Global.swap_indexes.size() != 0:
		$sidebar/Player_buttons/stick.hide()
		$sidebar/Player_buttons/twist.hide()
	
	if Global.swap_indexes.size() == 2:
		
		if Global.swap_indexes[0]["player"] == "pl":
			var temp_card1 = opponent_hand[Global.swap_indexes[1]["index"]]
			var temp_card2 = player_hand[Global.swap_indexes[0]["index"]]
			
			opponent_hand[Global.swap_indexes[1]["index"]] = temp_card2
			player_hand[Global.swap_indexes[0]["index"]] = temp_card1
			opponent_hand[Global.swap_indexes[1]["index"]]["show"] = false
			player_hand[Global.swap_indexes[0]["index"]]["show"] = true
			
			refresh_all_cards()
			Global.swap_indexes = []
			$sidebar/Player_buttons/stick.show()
			$sidebar/Player_buttons/twist.show()
			Signalbus.refresh_totals.emit()

	%money.text = "Money: £" + str(Global.money)
	%bet_amount.text = "Bet: £" + str(Global.bet_amount)
	
	%opponent_total.text = "Total: " + str(opponent_total)
	%player_total.text = "Total: " + str(player_total)
	$sidebar/opponent_sidebar/op_bet_amount.text = "Bet: £" + str(Global.bet_amount)
	if Global.phase == "bet":
		$bet.show()
		$game.hide()
		$sidebar/Player_buttons.hide()
	else:
		$game.show()
		$bet.hide()
		$sidebar/Player_buttons.show()
		if opponent_stick and !round_over:
			%op_stuck.show()
		else:
			%op_stuck.hide()
		
		if player_stick and !round_over:
			%pl_stuck.show()
		else:
			%pl_stuck.hide()
		
		if player_bust:
			$sidebar/Player_buttons/stick.hide()
			$sidebar/Player_buttons/twist.hide()
			%player_total.add_theme_color_override("font_color",Color(0.678, 0.0, 0.089, 1.0))
		
		if phase != "player":
			%Player_buttons.hide()
		else:
			%Player_buttons.show()
		
		if phase == "opponent" and !opponent_stick and !round_over and !already_drawn:
			opponent_draw()	
		
		if player_stick and opponent_stick and !round_over:
			just_finished = true
		
		if just_finished:
			var index = 0
			%opponent_total.show()
			$bet/error_label.text = ""
			for i in opponent_hand:
				i["show"] = true
				Signalbus.update_card.emit(opponent_hand, index, "op")
				index += 1
			$round_end.show()	
			if opponent_bust:
				print("you win!")
				$round_end/Label.text = "Opponent Bust!"
				Global.money += Global.bet_amount * 2
				
			elif player_bust:
				print("you lose")
				Global.opponent_money += Global.bet_amount *2
				$round_end/Label.text = "Bust..."
				
			elif player_total > opponent_total:
				print("you win!")
				Global.money += Global.bet_amount * 2
				$round_end/Label.text = "Win!"
			elif player_total < opponent_total:
				Global.opponent_money += Global.bet_amount*2
				$round_end/Label.text = "Loss..."
			else:
				$round_end/Label.text = "Draw..."
				Global.opponent_money += Global.bet_amount
				Global.money += Global.bet_amount
				
			just_finished = false
			round_over = true
			Global.rounds_played += 1
			if (Global.rounds_played+1) % 3 == 0:
				Global.add_potion()
			
			spawn_potions()
			await get_tree().create_timer(1.0).timeout 
			%opponent_total.hide()
			Global.bet_amount = 0
			Global.phase = "bet"
			$round_end.hide()
			if Global.money < Global.bet_amount:
				Global.won = false
				get_tree().change_scene_to_file("res://scenes/endscreen.tscn")
			if Global.opponent_money < Global.bet_amount:
				Global.won = true
				get_tree().change_scene_to_file("res://scenes/endscreen.tscn")
				
			
func add_cards(person:Array, amount:int, grid:GridContainer, player):
	var random_index = -1
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	for i in range(amount):
		if !deck.is_empty():
			if player == "pl":
				deck[0]["show"] = true
			else:
				deck[0]["show"] = false
			var card_chosen = deck[0]
			deck.pop_at(0)
			person.append(card_chosen)
			
			check_overload(person,false, player)
			
			
				
			if grid:
				var card_s = card_scene.instantiate()
				grid.add_child(card_s)
				card_s.setup(card_chosen, person.size()-1,player)
				
				await get_tree().process_frame
				if player == "pl":
					$game/ScrollContainer2.scroll_horizontal = grid.size.x
				else:
					$game/ScrollContainer.scroll_horizontal = grid.size.x
func update_aces(list,player):
	var index = 0
	for i in list:
		if i["rank"] == "ace" and !i.has("deranked"):
			i["value"] -= 10
			i["deranked"] = true
			Signalbus.update_card.emit(list, index, player)
			return
		index += 1
		
func check_overload(list, tried:bool, player):
	var total = 0
	
	for i in list:
		if !i["rank"] in Global.face_cards:
			i["name"] = instance.to_words(i["value"]) + " of " + i["suit"]
			i["rank"] = instance.to_words(i["value"])
		total += i["value"]
	
	if player == "op":
		opponent_total = total
	if player == "pl":
		player_total = total
			
	if total > maximum and !tried:
		update_aces(list,player)
		check_overload(list, true, player)	
	elif total > maximum and tried:
		if player == "op":
			opponent_bust = true
			just_finished = true
			
		if player == "pl":
			player_bust = true
			just_finished = true
		return true
	else:
		return false


func _on_stick_pressed() -> void:
	already_drawn = false
	player_stick = true
	Global.player_stuck = true
	if !opponent_stick:
		phase = "opponent"


func _on_twist_pressed() -> void:
	add_cards(player_hand,1,player_grid, "pl")
	sfx.stream = drawsfx
	sfx.play()
	already_drawn = false
	if !opponent_stick:
		phase = "opponent"


func get_bot_draw_odds(risk:float):
	var odds = 1-((-1/risk) * (opponent_total-maximum)**2 - 0.25 * (opponent_total-maximum) + 1)
	odds = clamp(odds,0,1)
	return odds
	

func opponent_draw():
	var odds = get_bot_draw_odds(20)
	var rand = randf()
	already_drawn = true
	await get_tree().create_timer(0.5).timeout 
	if odds > rand:
		sfx.stream = drawsfx
		sfx.play()
		add_cards(opponent_hand,1,opponent_grid, "op")
		already_drawn = true
		await get_tree().create_timer(0.5).timeout 
		if !player_stick:
			phase = "player"
		else:
			already_drawn = false
	else:
		already_drawn = true
		opponent_stick = true
		await get_tree().create_timer(0.5).timeout 
		if !player_stick:
			phase = "player"
		
	
func _on_recalculate_totals() -> void:
	check_overload(player_hand, false, "pl")
	check_overload(opponent_hand, false, "op")
	spawn_potions()

func spawn_potions():
	for child in %player_spell_grid.get_children():
		child.queue_free()
		
	var index = 0
	for i in Global.player_potions:
		if %player_spell_grid and i["uses_left"] > 0:
			var spell_s = spell_scene.instantiate()
			%player_spell_grid.add_child(spell_s)
			spell_s.potion_name= i["potion_type"]
			spell_s.potion_desc = i["potion_desc"]
			spell_s.maximum_uses = i["maximum_uses"]
			spell_s.uses_left = i["uses_left"]
			spell_s.player_owned = true
			spell_s.potion_type = i["code"]
			spell_s.spawn_point = spell_s.global_position
			spell_s.index = index
		index += 1



func _on_close_pressed() -> void:
	$game/action_ui.hide()
	for child in %temp_grid.get_children():
		child.queue_free()
		
func _fortune(amount):
	$game/action_ui.show()
	var temp_cards = []
	var indexes_remaining = []
	
	for i in range(amount):
		if !deck.is_empty():
			deck[i]["show"] = true
			var card_chosen = deck[i]
			temp_cards.append(card_chosen)
			indexes_remaining.append(i)
	
	for i in range(amount):
		var index = indexes_remaining.pick_random()
		indexes_remaining.erase(index)
		var card_s = card_scene.instantiate()
		%temp_grid.add_child(card_s)
		card_s.setup(temp_cards[index], index,"pl")
		
	

func delete_card(index,player):
	if player == "pl":
		player_hand.pop_at(index)
		check_overload(player_hand, false, "pl")
		spawn_potions()


func _on_submit_pressed() -> void:
	var price_written: float = 0.0
	if price_edit.text.is_valid_float():
		price_written = snapped(price_edit.text.to_float(), 0.01)

	if not price_edit.text.is_valid_float():
		error_label.text = "Price is not valid (do not include £)."
	elif price_written < Global.minimum_bet:
		error_label.text = "Price must be at least £" + str(Global.minimum_bet)
	elif price_written > Global.money:
		error_label.text = "Bet higher than money!."
	elif price_written > Global.opponent_money:
		error_label.text = "Bet higher than opponent money!."
	else:
		_setup()
		Global.bet_amount = price_written
		Global.money -= Global.bet_amount
		Global.opponent_money -= Global.bet_amount
		Global.phase = "play"
		price_edit.text = ""
		Global.minimum_bet += 5 + 2*Global.rounds_played

func refresh_all_cards():
	var index = 0
	
	for i in player_grid.get_children():
		i.queue_free()
	for i in opponent_grid.get_children():
		i.queue_free()
	

	
	for i in player_hand:
		var card_s = card_scene.instantiate()
		player_grid.add_child(card_s)
		card_s.setup(i, index,"pl")
		index  += 1
	
	index = 0
	
	for i in opponent_hand:
		var card_s = card_scene.instantiate()
		opponent_grid.add_child(card_s)
		card_s.setup(i, index,"op")
		index += 1
		

func gambler_brew(player):
	for i in player_grid.get_children():
		i.queue_free()
	
	var leng = player_hand.size()
	
	player_hand = []
	
	add_cards(player_hand,leng,player_grid,player)
	refresh_all_cards()


func _on_button_pressed() -> void:
	price_edit.text = str(Global.money)
	if Global.money > Global.opponent_money:
		price_edit.text = str(Global.opponent_money)
func force_win():
	var index = 0
	$bet/error_label.text = ""
	for i in opponent_hand:
		i["show"] = true
		Signalbus.update_card.emit(opponent_hand, index, "op")
		index += 1
	$round_end.show()

	Global.money += Global.bet_amount * 2
	$round_end/Label.text = "Win!"
				
	just_finished = false
	round_over = true
	Global.rounds_played += 1
	if (Global.rounds_played+1) % 3 == 0:
		Global.add_potion()
			
	spawn_potions()
	await get_tree().create_timer(1.0).timeout
	Global.bet_amount = 0
	Global.phase = "bet"
	$round_end.hide()
	if Global.money < Global.minimum_bet:
		Global.won = false
		get_tree().change_scene_to_file("res://scenes/endscreen.tscn")
	if Global.opponent_money < Global.minimum_bet:
		Global.won = true
		get_tree().change_scene_to_file("res://scenes/endscreen.tscn")

func force_draw():
	already_drawn = true
	await get_tree().create_timer(0.5).timeout
	sfx.stream = drawsfx
	sfx.play()
	add_cards(opponent_hand,1,opponent_grid, "op")
	already_drawn = true
	await get_tree().create_timer(0.5).timeout
	if !player_stick:
		phase = "player"
	else:
		already_drawn = false


func _on_button_2_pressed() -> void:
	price_edit.text = str(Global.minimum_bet)
