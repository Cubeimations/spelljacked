extends Node



var suits = ["clubs", "diamonds", "spades", "hearts"]
var value = [11,2,3,4,5,6,7,8,9,10,10,10,10]
var ranks = ["ace","two","three","four","five","six","seven","eight","nine","ten","jack","queen","king"]
var face_cards = ["jack","queen","king","ace"]
var money:int = 100
var opponent_money = 500
var bet_amount:int = 0
var phase = "bet"
var minimum_bet = 10.0

var won = false

var button_position = Vector2.ZERO
var current_potion_holding = ""
var most_recent_collided = null

var swap_indexes = []

var rounds_played = 0
var player_stuck = false

var player_potions = [{"potion_type":"3 Up Brew", "potion_desc": "Gives a non-face card you own +3 value.", "maximum_uses":3, "max_filled ":0.7, "uses_left":3, "code":"up3"}]
var instance = NumberToWords.new()

var all_potions = [{"potion_type":"3 Up Brew", "potion_desc": "Gives a non-face card +3 value.", "maximum_uses":3, "max_filled ":0.7, "uses_left":3, "weight": 150,"code":"up3"},
{"potion_type":"Fortune seeker", "potion_desc": "Shows the top 3 cards in the deck, in a random order.", "maximum_uses":2, "max_filled ":0.7, "uses_left":2, "weight": 100,"code":"fos"},
{"potion_type":"Paper melter", "potion_desc": "Deletes a card of choice which you have.", "maximum_uses":3, "max_filled ":0.7, "uses_left":3, "weight": 100,"code":"pam"},
{"potion_type":"Swapper Sigil", "potion_desc": "Swaps a card you have with an opponent's card.", "maximum_uses":2, "max_filled ":0.7, "uses_left":2, "weight": 100,"code":"sws"},
{"potion_type":"Gambler's Brew", "potion_desc": "Discard all cards you have and draw that many.", "maximum_uses":4, "max_filled ":0.7, "uses_left":4, "weight": 100,"code":"gab"},
{"potion_type":"3 Down Brew", "potion_desc": "Gives a non-face card -3 value if possible.", "maximum_uses":3, "max_filled ":0.7, "uses_left":3, "weight": 150,"code":"do3"},
{"potion_type":"Winner's Brew", "potion_desc": "Win a bet.", "maximum_uses":1, "max_filled ":0.7, "uses_left":1, "weight": 40,"code":"wib"},
{"potion_type":"Force Draw", "potion_desc": "Force your opponent to draw.", "maximum_uses":2, "max_filled ":0.7, "uses_left":2, "weight": 80,"code":"fod"}]
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func refresh_deck():
	var deck: Array = []
	var index: int = 0
	
	for suit in suits:
		for rank in ranks:
			var face = rank in face_cards
			var num = instance.to_words(value[index])
			
			deck.append({"suit":suit,"rank":rank, "value":value[index],
			 "show":false, "face":face, "num": num, "name": rank.capitalize() + " of " + suit.capitalize()})
			index += 1	
		index = 0
	deck.shuffle()
	return deck

func reset():
	var player_potions = [{"potion_type":"3 Up Brew", "potion_desc": "Gives a non-face card you own +3 value.", "maximum_uses":3, "max_filled ":0.7, "uses_left":3, "code":"up3"}]
	won = false
	money = 100
	opponent_money = 500
	minimum_bet = 10.0
	rounds_played = 0
	refresh_deck()

func add_potion():
	if player_potions.size() < 5:
		var total_weight = 0
		for i in all_potions:
			total_weight += i["weight"]
		
		var randint = randi_range(0,total_weight)
		var index = -1
		while randint > 0:
			index += 1
			randint -= all_potions[index]["weight"]
			
		var add = all_potions[index] 
		player_potions.append(add)
	
