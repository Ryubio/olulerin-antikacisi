extends Node
## Seedable deterministic pseudo-random generator singleton for Ölülerin Antikacısı

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var current_seed: int = 1337

func _ready() -> void:
	set_seed(int(Time.get_unix_time_from_system()))

func set_seed(seed_value: int) -> void:
	current_seed = seed_value
	_rng.seed = current_seed

func rand_float() -> float:
	return _rng.randf()

func rand_range_f(from: float, to: float) -> float:
	return _rng.randf_range(from, to)

func rand_range_i(from: int, to: int) -> int:
	return _rng.randi_range(from, to)

func pick_random(array: Array):
	if array.is_empty():
		return null
	var idx: int = _rng.randi_range(0, array.size() - 1)
	return array[idx]

func roll_chance(percentage: float) -> bool:
	return rand_float() * 100.0 < percentage
