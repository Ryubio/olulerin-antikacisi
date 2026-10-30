extends Node

var game_state: Dictionary = {}

func _ready():
    load_game_state()

func load_game_state():
    var save_file = File.new()
    if save_file.file_exists("user://game_state.tres"):
        save_file.open("user://game_state.tres", File.READ)
        game_state = save_file.get_as_typed_array()
        save_file.close()

func save_game_state():
    var save_file = File.new()
    save_file.open("user://game_state.tres", File.WRITE)
    save_file.store_var(game_state)
    save_file.close()

func get_game_state():
    return game_state

func set_game_state(state: Dictionary):
    game_state = state
    save_game_state()
