extends Node2D

@export var nom_scene : PackedScene

var game_running : bool
var game_over : bool
var scroll
var score
const SCROLL_SPEED : int = 4
var screen_size : Vector2i
var ground_height : int
var noms : Array
const NOM_DELAY : int = 100
const  NOM_RANGE : int = 200

func _ready():
	screen_size = get_window().size
	ground_height = $ground.get_node("Sprite2D").texture.get.height()
	new_game()
	
func new_game():
	game_running = false
	game_over = false
	score = 0
	scroll = 0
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
	
func start_game():
	game_running = true
	$fih.flying = true
	$fih.flap()
	$NomTimer.start()
	
func _process(delta):
	if game_running:
		scroll += SCROLL_SPEED
		if scroll >= screen_size.x:
			scroll = 0
			$ground.position.x = -scroll
	for nom in noms:
		nom.position.x -= SCROLL_SPEED

func _on_nom_timer_timeout() -> void:
	generate_nom()
	
func generate_nom():
	var nom = nom_scene.instantiate()
	nom.position.x = screen_size.x + NOM_DELAY
	nom.position.y = (screen_size.y - ground_height) / 2 + randi_range(-NOM_RANGE, NOM_RANGE)
	nom.hit.connect(fih_hit)
	add_child(nom)
	noms.append(nom)
	
func check_top():
	if $fih.position.y < 0:
		$fih.falling = true
		stop_game()
		
func stop_game():
	$NomTimer.stop()
	$fih.flying = false
	game_running = false
	game_over = true
	
func fih_hit():
	pass
