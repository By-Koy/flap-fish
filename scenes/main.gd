class_name main
extends Node

const corals_scene = preload("res://scenes/coral.tscn")
#loading our icicles scene so we can make copies of it

const SPACING = 450.0
#how far apart each pair of icicles is

const SPAWN_AHEAD = 3000.0
#how far in front of santa we create icicles

const GAP_Y_MIN = -193.0
const GAP_Y_MAX = 129.0
#the lowest and highest the centre of the gap can be.
#(the playable area is from y=64 to y=576, our gap is 220 tall,
#and i left a 30px margin so the gap never touches the floor or ceiling)

var next_coral_x = 900.0
#where the very first pair goes


static var score = 0

var game_over = false
var can_restart = false

var coral_list = []
#all the icicles that currently exist, oldest first

@onready var player = $Player
@onready var borders = $Borders
@onready var score_label = $UI/ScoreLabel
@onready var message_label = $UI/MessageLabel

func _ready() -> void: #NEW
	player.died.connect(_on_player_died)
	#whenever the player emits "died", run the function at the bottom of this script

func _process(_delta: float) -> void:
	borders.position.x = player.position.x

	#keep creating icicles until we've got enough in front of santa
	while next_coral_x < player.position.x + SPAWN_AHEAD:
		spawn_corals(next_coral_x)
		next_coral_x += SPACING

	#delete the oldest icicles once they're way behind santa.
	#(they're stored oldest first, so we only ever need to check the first one!)
	if coral_list.size() > 0 and coral_list[0].position.x < player.position.x - 1000.0:
		coral_list.pop_front().queue_free()
	
	#hide the "press space" message as soon as santa takes off (NEW)
	if player.started and not game_over:
		message_label.hide()
	#press space to try again once we've crashed
	if can_restart and Input.is_action_just_pressed("Jump"):
		get_tree().reload_current_scene()

func _on_scored() -> void:
	score += 1
	score_label.text = str(score)

func spawn_corals(x: float) -> void:
	var coral = corals_scene.instantiate()
	coral.position = Vector2(x, randf_range(GAP_Y_MIN, GAP_Y_MAX))
	#randf_range picks a random decimal number between the two we give it
	coral.scored.connect(_on_scored)
	add_child(coral)
	coral_list.append(coral)

func _on_player_died() -> void: #NEW
	game_over = true
	message_label.text = "oh no, the moon is not impressed :(\npress space to try again"
	message_label.show()
	score = 0
	await get_tree().create_timer(0.5).timeout
	#"await" pauses this function for half a second so you can't instantly restart
	#by accident while you're still spamming the jump button
	can_restart = true
