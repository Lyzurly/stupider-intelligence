class_name Battle_PlayerTeam extends Node3D
static var ref: Battle_PlayerTeam
func _init() -> void:
	ref = self
	
const _CURRENT_POSX: float = -1.3
const _WAITING_POSX: float = 0.
const _DEAD_POSX: float = 1.


@onready var _player1: Node3D = %Player1_MeshContainer
@onready var _player2: Node3D = %Player2_MeshContainer2
@onready var _player3: Node3D = %Player3_MeshContainer3
@onready var _player4: Node3D = %Player4_MeshContainer4

@onready var _slot1_name_label: Label3D = %Char1Name_Label3D
@onready var _slot2_name_label: Label3D = %Char2Name_Label3D
@onready var _slot3_name_label: Label3D = %Char3Name_Label3D
@onready var _slot4_name_label: Label3D = %Char4Name_Label3D

var _all_players: Array[Node3D] = []

func _ready() -> void:
	_ready_players()
	
func _ready_players() -> void:
	#_slot1_name_label.text = \
		#Manage_Party.ref.get_party_data(
			#Manage_Party.CHARACTERS.CHARACTER1
	
	var party_data: Dictionary[Manage_Party.CHARACTERS,Dictionary] = \
		Manage_Party.ref.get_party_data()
		
	for character in party_data.keys():
		var is_in_party: bool = \
			party_data[character][
			Manage_Party.PARTY_CONTENT.IN_PARTY]
		var order: int = \
			party_data[character][
			Manage_Party.PARTY_CONTENT.ORDER]
			
		if not is_in_party:
			match order:
				1: assert(false,"whoalmao why der no player 1 in party")
				2: _player2.hide()
				3: _player3.hide()
				4: _player4.hide()
			continue

		var charname: String = \
			party_data[character][
			Manage_Party.PARTY_CONTENT.NAME]
			
		match order:
			1: 
				_slot1_name_label.text = charname
				_all_players.append(_player1)
			2: 
				_slot2_name_label.text = charname
				_all_players.append(_player2)
			3: 
				_slot3_name_label.text = charname
				_all_players.append(_player3)
			4: 
				_slot4_name_label.text = charname
				_all_players.append(_player4)

func set_current_attacker(
to_char: Manage_Party.CHARACTERS,
to_char_of_order: int
) -> void:
	var current_player: Node3D
	match to_char_of_order:
		1:
			current_player = _player1
		2:
			current_player = _player2
		3:
			current_player = _player3
		4:
			current_player = _player4
	
	var party_data: Dictionary[Manage_Party.CHARACTERS,Dictionary] = \
		Manage_Party.ref.get_party_data()
	for player in _all_players:
		var player_is_alive: int = \
			party_data[to_char][
			Manage_Party.PARTY_CONTENT.ALIVE]
		if player_is_alive:
			player.position.x = _WAITING_POSX
		else:
			player.position.x = _DEAD_POSX
			
	current_player.position.x = _CURRENT_POSX
	
	var all_nametags: Array[Label3D] = [
		_slot1_name_label,_slot2_name_label,
		_slot3_name_label,_slot4_name_label
		]
	var order_for_current: int = to_char_of_order - 1
	for i in all_nametags.size():
		var current_nametag:Label3D = all_nametags[i]
		if current_nametag == all_nametags[order_for_current]:
			current_nametag.visible = true
		else:
			current_nametag.visible = false
	
	
func _change_formation(to:Array[Vector3]) -> void:
	_player1.global_position = to[0]
	_player2.global_position = to[1]
	_player3.global_position = to[2]
	_player4.global_position = to[3]
