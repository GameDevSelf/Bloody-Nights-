extends ColorRect
## Dark room in normal view. Two levels: pitch black or faintly dark.
## Fades out while the camcorder is raised, because night vision shows the room.

enum Level { FAINT, PITCH }

@export var level: Level = Level.PITCH
@export var player_path: NodePath

const DARKNESS_PITCH := 1.0
const DARKNESS_FAINT := 0.6

var _mat: ShaderMaterial
var _player: Node2D
## Set by code when the zone is built at runtime. Overrides player_path.
var player_node: Node2D


func _ready() -> void:
	_mat = material as ShaderMaterial
	_player = player_node if player_node else get_node_or_null(player_path) as Node2D
	_mat.set_shader_parameter("darkness", DARKNESS_PITCH if level == Level.PITCH else DARKNESS_FAINT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = not CameraState.raised
	CameraState.raised_changed.connect(_on_raised)


func _process(_delta: float) -> void:
	if _player:
		_mat.set_shader_parameter("player_pos", _player.global_position)


func _on_raised(r: bool) -> void:
	visible = not r
