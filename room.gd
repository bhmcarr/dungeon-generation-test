extends Node2D

var exit_nodes = []
@onready var exits: Node2D = $Exits
@onready var overlap_hitbox: Area2D = $OverlapHitbox

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group("rooms")
	exit_nodes = exits.get_children()

#func _physics_process(delta: float) -> void:
	#if overlap_hitbox.get_overlapping_areas().size() > 0:
		#queue_free()

func get_exits():
	var exit_nodes = exits.get_children()
	var filtered_exits = []
	# filter out used exits
	for exit in exit_nodes:
		if !exit.connected:
			filtered_exits.push_back(exit)
	return filtered_exits
