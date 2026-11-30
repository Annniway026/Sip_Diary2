extends RefCounted
const Game = preload("res://scripts/game.gd")
var modes: Array = ["keyboard","keyboard"]
var pad_id=-1
var blocked: Array = [true,true]
var recipes: Array = ["gin","gin"]
var recipe_choices: Array = ["gin","whiskey","water"]
var ingredients: Array=["",""]
var ingredient_choices: Array=[]
const KEYS = [[KEY_A,KEY_D,KEY_W,KEY_S,KEY_E,KEY_Q,KEY_R,KEY_F,KEY_G],[KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_ENTER,KEY_SLASH,KEY_SHIFT,KEY_KP_1,KEY_KP_2]]
var right_shift=false

func choose_pad():
	# Explicit assignment is performed on setup selection or reconnection only.
	var devices=Input.get_connected_joypads()
	pad_id=devices[0] if not devices.is_empty() else -1
	blocked[1]=true

func clear():
	blocked=[true,true]
	right_shift=false

func cycle_recipe(player: int):
	if not ingredient_choices.is_empty():
		cycle_ingredient(player,1); return
	var choices=recipe_choices
	recipes[player]=choices[(choices.find(recipes[player])+1)%choices.size()]

func cycle_ingredient(player: int,direction: int):
	if ingredient_choices.is_empty(): return
	ingredients[player]=ingredient_choices[posmod(ingredient_choices.find(ingredients[player])+direction,ingredient_choices.size())]

func sample(player: int) -> Dictionary:
	var input=Game.neutral()
	input.recipe=recipes[player]
	if modes[player]=="agent": return input
	if modes[player]=="gamepad":
		if pad_id<0 or not Input.get_connected_joypads().has(pad_id): return input
		var v=Vector2(Input.get_joy_axis(pad_id,JOY_AXIS_LEFT_X),Input.get_joy_axis(pad_id,JOY_AXIS_LEFT_Y))
		var d=Vector2(int(Input.is_joy_button_pressed(pad_id,JOY_BUTTON_DPAD_RIGHT))-int(Input.is_joy_button_pressed(pad_id,JOY_BUTTON_DPAD_LEFT)),int(Input.is_joy_button_pressed(pad_id,JOY_BUTTON_DPAD_DOWN))-int(Input.is_joy_button_pressed(pad_id,JOY_BUTTON_DPAD_UP)))
		var pressed=[]
		for button in [JOY_BUTTON_A,JOY_BUTTON_B,JOY_BUTTON_X,JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_SHOULDER]:
			if Input.is_joy_button_pressed(pad_id,button): pressed.append(button)
		input=pad_frame(v,d,pressed); input.recipe=recipes[player]
	else:
		var k=KEYS[player]
		input.move=Vector2(int(Input.is_physical_key_pressed(k[1]))-int(Input.is_physical_key_pressed(k[0])),int(Input.is_physical_key_pressed(k[3]))-int(Input.is_physical_key_pressed(k[2])))
		input.interact=Input.is_physical_key_pressed(k[4])
		input["pass"]=Input.is_physical_key_pressed(k[5])
		input.pickup=Input.is_physical_key_pressed(k[6]) if player==0 else right_shift
		input.choice=1 if Input.is_physical_key_pressed(k[7]) or player==1 and Input.is_physical_key_pressed(KEY_K) else 2 if Input.is_physical_key_pressed(k[8]) or player==1 and Input.is_physical_key_pressed(KEY_L) else 0
	input.ingredient=ingredients[player]
	if blocked[player]:
		if not input.interact and not input["pass"] and not input.pickup and input.choice==0 and input.move.length()<0.1: blocked[player]=false
		return Game.neutral()
	return input

func axis(v: float) -> float:
	return 0.0 if absf(v)<=0.2 else signf(v)*(absf(v)-0.2)/0.8

func pad_frame(axes: Vector2,dpad: Vector2,pressed: Array) -> Dictionary:
	var input=Game.neutral()
	input.move=dpad if dpad!=Vector2.ZERO else Vector2(axis(axes.x),axis(axes.y))
	input.interact=JOY_BUTTON_A in pressed
	input["pass"]=JOY_BUTTON_B in pressed
	input.pickup=JOY_BUTTON_X in pressed
	input.choice=1 if JOY_BUTTON_LEFT_SHOULDER in pressed else 2 if JOY_BUTTON_RIGHT_SHOULDER in pressed else 0
	return input
