extends Node2D

@export var nom_scene : PackedScene

var game_running : bool
var game_over : bool
var score : int
const SCROLL_SPEED : int = 4
var screen_size : Vector2i
var ground_height : int
var noms : Array
const NOM_DELAY : int = 100
const NOM_RANGE : int = 200
const NOM_GAP_CENTER : int = 195

func _ready():
	screen_size = Vector2i(get_viewport_rect().size)
	var ground_sprite = $ground.get_node("Sprite2D")
	ground_height = int(ground_sprite.texture.get_height() * ground_sprite.scale.y)
	new_game()

func new_game():
	game_running = false
	game_over = false
	score = 0
	$ScoreLabel.text = "SCORE: " + str(score)
	$GAMEOVER.hide()
	get_tree().call_group("noms", "queue_free")
	noms.clear()
	generate_nom()
	$fih.reset()

func _input(event):
	if game_over == false:
		if event is InputEventMouseButton:
			if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
				if game_running == false:
					start_game()
				else:
					if $fih.flying:
						$fih.flap()
						check_top()

func start_game():
	game_running = true
	$fih.flying = true
	$fih.flap()
	$NomTimer.start()

func _process(_delta):
	if game_running:
		for nom in noms.duplicate():
			nom.position.x -= SCROLL_SPEED
			if nom.position.x < -300:
				noms.erase(nom)
				nom.queue_free()

func _on_nom_timer_timeout() -> void:
	generate_nom()

func generate_nom():
	var nom = nom_scene.instantiate()
	nom.position.x = screen_size.x + NOM_DELAY
	var gap_center = (screen_size.y - ground_height) / 2.0 + randi_range(-NOM_RANGE, NOM_RANGE)
	nom.position.y = gap_center - NOM_GAP_CENTER
	nom.hit.connect(fih_hit)
	nom.scored.connect(scored)
	nom.add_to_group("noms")
	add_child(nom)
	noms.append(nom)

func scored():
	if game_running:
		score += 1
		$ScoreLabel.text = "SCORE: " + str(score)

func check_top():
	if $fih.position.y < 0:
		$fih.falling = true
		stop_game()

func stop_game():
	$NomTimer.stop()
	$GAMEOVER.show()
	$fih.flying = false
	game_running = false
	game_over = true

func fih_hit():
	if game_over:
		return
	$fih.falling = true
	stop_game()

func _on_ground_hit() -> void:
	$fih.falling = false
	stop_game()

func _on_gameover_restart() -> void:
	new_game()
