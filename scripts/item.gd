extends RigidBody3D
class_name Interactable

@export var item_name: String = "Item"
@export var item_icon: Texture2D 

# НОВОЕ: Точное имя узла, который лежит в руке (например, "plate_food" или "keyring2")
@export var hand_node_name: String = "" 

func interact() -> void:
	print("Вы подобрали: ", item_name)
	queue_free() # Сама вещь на земле исчезает
