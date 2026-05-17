extends RigidBody3D
class_name Interactable

# Название для консоли
@export var item_name: String = "Item"

# 2D-картинка для панели инвентаря (перетащить в Инспекторе)
@export var item_icon: Texture2D 

func interact() -> void:
	print("Вы подобрали: ", item_name)
	queue_free() # Объект исчезает из 3D-мира
