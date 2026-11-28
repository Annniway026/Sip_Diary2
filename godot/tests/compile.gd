extends SceneTree
const Game = preload("res://scripts/game.gd")
const Agent = preload("res://scripts/agent.gd")
const Router = preload("res://scripts/input_router.gd")
func _initialize():
	var game=Game.new()
	print("NATIVE PROFILES: ",game.profiles.size())
	quit(0 if game.profiles.size()==21 else 1)
