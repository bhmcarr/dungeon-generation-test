extends Node2D

var rooms: Array[PackedScene] = [
	load("res://room_1.tscn"),
	load("res://room_2.tscn"),
	load("res://room_3.tscn"),
	load("res://room_4.tscn"),
	load("res://room_5.tscn"),
	load("res://room_6.tscn"),
	#load("res://room_7.tscn"),
]
@onready var generate_button: Button = $CanvasLayer/GenerateButton
@onready var camera_2d: Camera2D = $Camera2D

var placed_rooms = []

var rng = RandomNumberGenerator.new()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

func _generate_rooms():
	# place the first room
	var first_room = rooms[rng.randi_range(0, rooms.size()-1)].instantiate()
	add_child(first_room)
	placed_rooms.push_back(first_room)
	
	for i in range(0, 100000):
		# pick a random room
		var new_room = rooms[rng.randi_range(0, rooms.size()-1)].instantiate()
		add_child(new_room)
		
		# connect this room's exit to an appropriate matching exit
		# choose an exit from previous room
		#var prev_room_exits = placed_rooms.back().get_exits()
		var prev_room_exits = placed_rooms[rng.randi_range(0, placed_rooms.size()-1)].get_exits()
		# get one that matches
		var exit_to_connect = null
		var matching_exit = null
		for exit in prev_room_exits:
			if exit.connected:
				continue
			var matching_exit_type = get_matching_exit_type(exit.exit_type)
			for new_room_exit in new_room.get_exits():
				if new_room_exit.exit_type == matching_exit_type:
					exit_to_connect = exit
					matching_exit = new_room_exit
					# mark exits as used
					exit.connected = true
					new_room_exit.connected = true
					break
			if exit_to_connect != null:
				break
		
		# connect the rooms
		if exit_to_connect != null:
			snap_room_to_connector(new_room, exit_to_connect, matching_exit)
			# check the new room to make sure it doesn't overlap another room
			if await rooms_overlap(new_room):
				new_room.queue_free()
			else:
				placed_rooms.push_back(new_room)
		else:
			new_room.queue_free()
	
	# finish up
	#camera_2d.position = placed_rooms[placed_rooms.size() / 2].position
	generate_button.disabled = false
	

func rooms_overlap(new_room):
	await get_tree().physics_frame
	return new_room.overlap_hitbox.has_overlapping_areas()

		
func get_matching_exit_type(exit_type: Global.ExitType):
	match exit_type:
		Global.ExitType.North:
			return Global.ExitType.South
		Global.ExitType.South:
			return Global.ExitType.North
		Global.ExitType.East:
			return Global.ExitType.West
		Global.ExitType.West:
			return Global.ExitType.East

func snap_room_to_connector(new_room, target_connector: Marker2D, new_room_connector: Marker2D) -> void:
	# Move new_room so that new_room_connector lines up with target_connector
	var offset = target_connector.global_position - new_room_connector.global_position
	new_room.global_position += offset


func _on_button_pressed() -> void:
	generate_button.disabled = true
	get_tree().call_group("rooms", "queue_free")
	placed_rooms = []
	_generate_rooms()
