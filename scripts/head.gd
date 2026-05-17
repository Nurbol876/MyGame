extends Node3D

# Ссылки на узлы
@onready var raycast: RayCast3D = $Camera3D/RayCast3D
@onready var inventory_list: HBoxContainer = $"../UI/MarginContainer/InventoryList"

const MAX_SLOTS: int = 5 # Количество слотов инвентаря

func _ready() -> void:
	# Генерируем пустые ячейки при старте
	for i in range(MAX_SLOTS):
		create_empty_slot()

func _unhandled_input(event: InputEvent) -> void:
	# Проверка нажатия клавиши взаимодействия (E)
	if event.is_action_pressed("interact"):
		try_interact()

func try_interact() -> void:
	if raycast.is_colliding():
		var collider = raycast.get_collider()
		var item = collider.get_parent()
		
		# Если это наш интерактивный предмет
		if item is Interactable:
			# 1. Отправляем картинку в нижний инвентарь
			add_item_to_ui(item.item_icon)
			
			# 2. Удаляем 3D-объект с уровня
			item.interact()

# ==========================================
# ЛОГИКА UI (ИНВЕНТАРЬ)
# ==========================================
func create_empty_slot() -> void:
	var slot_panel = PanelContainer.new()
	slot_panel.custom_minimum_size = Vector2(64, 64)
	
	# Настройка дизайна ячейки
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.0, 0.0, 0.0, 0.6)
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.8, 0.8, 0.8, 0.7)
	slot_panel.add_theme_stylebox_override("panel", style)
	
	# Создаем контейнер для иконки
	var icon_rect = TextureRect.new()
	icon_rect.name = "Icon"
	icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	
	slot_panel.add_child(icon_rect)
	inventory_list.add_child(slot_panel)

func add_item_to_ui(icon: Texture2D) -> void:
	if icon == null:
		print("У предмета нет 2D-иконки в настройках!")
		return
		
	# Заполняем первую свободную ячейку
	for slot_panel in inventory_list.get_children():
		var icon_rect: TextureRect = slot_panel.get_node("Icon")
		
		if icon_rect.texture == null:
			icon_rect.texture = icon
			return
			
	print("Инвентарь полон!")
