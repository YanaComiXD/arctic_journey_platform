extends Area2D
signal picked_up

var textures = {
	"fish": "res://assets/fish.png",
	"diamond": "res://assets/diamonds.png"
}

func init (type, _position):
	$Sprite2D.texture = load(textures[type])
	position = _position

func _on_body_entered(body: Node2D) -> void:
	picked_up.emit()
	queue_free()
