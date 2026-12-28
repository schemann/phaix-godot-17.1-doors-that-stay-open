extends Node3D
## The Overload runs through the power lines. Before it comes, every lamp flickers: the warning.
## Then the lamps go out, and it sweeps from two rooms back through every room that exists.
## It throws open the next shut door too, goes through one more room and is gone. A locked door stops it.
## The doors it throws open stay open.
## Whoever stands in a room when it reaches the middle is dead. Whoever hides is not.

const Chain := preload("room_chain.gd")
const Health := preload("health.gd")
const Room := preload("room.gd")
const Seeds := preload("seeds.gd")

enum State {
	AWAY, ## Nothing happens.
	WARNING, ## The lamps flicker.
	SWEEPING, ## It is on its way through the rooms.
}

const WARN_TIME := 3.5 ## Seconds the lamps flicker.
const FLICKER_MIN := 0.2 ## Seconds between switches at least: fast flashes can trigger seizures.
const FLICKER_MAX := 0.5 ## The same, at most.
const SPEED := 14.0 ## Metres per second. The player walks 5.
const ROOMS_BACK := 2 ## It starts this many rooms before the one that warned you.
const START_BACK := 1.0 ## Metres behind the entrance of that room, on the other side of the wall.
const SPIN := 8.0 ## Radians per second its outer part turns.
const DAMAGE := 100 ## All the health there is.
const CAUSE := "The Overload"

var rooms: Dictionary[int, Room] ## Not a copy: always the rooms that exist right now.
var chain: Chain
var player: Node3D
var health: Health
var state := State.AWAY
var time_left := 0.0 ## Seconds of the warning left.
var until_switch := 0.0 ## Seconds until the lamps switch again.
var lit := true ## The lamps are on, right now in the flicker.
var rng := RandomNumberGenerator.new()
var warned_room := 0 ## The room that brought the warning.
var room_index := 0 ## The room it is in.
var extra_room := -1 ## The room behind the shut door it threw open: the last one on its way.
var route: Array[Vector3] = [] ## What is left to reach in this room: the middle, the exit.

@onready var warning_sound: AudioStreamPlayer = $WarningSound
@onready var approach_sound: AudioStreamPlayer3D = $ApproachSound
@onready var pass_sound: AudioStreamPlayer3D = $PassSound
@onready var spin: Node3D = $Spin

func setup(level_rooms: Dictionary[int, Room], new_player: Node3D) -> void:
	rooms = level_rooms
	player = new_player
	health = player.get_node("Health") as Health

## A new run: new plans, and nothing is left of the last warning.
func new_run(new_chain: Chain) -> void:
	chain = new_chain
	go_away()

## The player entered a room of the Overload. The same seed flickers the same way.
func warn(chain_seed: int, index: int) -> void:
	if state != State.AWAY:
		return
	rng.seed = Seeds.child(chain_seed, "flicker", index)
	warned_room = index
	state = State.WARNING
	time_left = WARN_TIME
	until_switch = 0.0
	lit = true

## Every room gets its plan's light back: a dark room is dark again.
func go_away() -> void:
	state = State.AWAY
	approach_sound.stop()
	hide()
	for index: int in rooms:
		rooms[index].set_lights(not chain.plans[index].dark)

func _physics_process(delta: float) -> void:
	match state:
		State.WARNING:
			_flicker(delta)
		State.SWEEPING:
			_sweep(delta)

## All lamps switch together, a dark room's too: the Overload is power, in every wire.
func _flicker(delta: float) -> void:
	time_left -= delta
	until_switch -= delta
	if until_switch <= 0.0:
		until_switch = rng.randf_range(FLICKER_MIN, FLICKER_MAX)
		lit = not lit
		_switch_lamps(lit)
		warning_sound.play() # one sound for every switch, so the two can never drift apart
	if time_left <= 0.0:
		_come()

## It starts two rooms back, or in the oldest room that still exists.
func _come() -> void:
	state = State.SWEEPING
	extra_room = -1
	approach_sound.play()
	var first := maxi(rooms.keys().min(), warned_room - ROOMS_BACK)
	global_position = rooms[first].entrance.global_transform * Vector3(0.0, 0.0, START_BACK)
	_enter_room(first)
	show()

## The lamps go out, again in every room: a room you just opened was built with its lamps on.
func _enter_room(index: int) -> void:
	_switch_lamps(false)
	room_index = index
	route = [rooms[index].global_position, rooms[index].exit.global_position]
	look_at(route[0])

## Straight on. At the middle the door ahead flies open, at the exit the next room begins.
## The way ends behind the extra room, or at a door that stayed shut.
func _sweep(delta: float) -> void:
	global_position = global_position.move_toward(route[0], SPEED * delta)
	spin.rotate_z(SPIN * delta)
	if global_position != route[0]:
		return
	route.remove_at(0)
	if route.size() == 1:
		look_at(route[0])
		_strike()
		if rooms.has(room_index) and room_index != extra_room: # a door may have freed it already
			_burst_door()
	elif room_index != extra_room and _has_next_room():
		_enter_room(room_index + 1)
	else:
		go_away()

## Whoever is in the room is hit; health.gd lets no hit through while you hide (tutorial 12).
func _strike() -> void:
	pass_sound.play()
	if rooms.has(room_index) and rooms[room_index].inside.overlaps_body(player):
		health.hurt(DAMAGE, CAUSE)

## The goal room has no exit, so there is no way through it: the Overload ends at its door.
func _has_next_room() -> bool:
	return rooms.has(room_index + 1) and rooms[room_index + 1].exit != null

## The door flies open, and the level builds the room behind it if there is none yet. A locked door stays shut.
func _burst_door() -> void:
	var door := rooms[room_index].door
	if door.locked:
		return
	if not rooms.has(room_index + 1):
		extra_room = room_index + 1
	door.open()
	_switch_lamps(false) # a new room is built with its lamps on

func _switch_lamps(on: bool) -> void:
	for room: Room in rooms.values():
		room.set_lights(on)
