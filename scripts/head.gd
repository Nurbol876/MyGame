extends Node3D

# Ссылки на узлы
@onready var raycast: RayCast3D = $Camera3D/RayCast3D
@onready var flash: SpotLight3D = $Camera3D/SpotLight3D
@onready var inventory_list: HBoxContainer = $"../UI/MarginContainer/InventoryList"
@onready var warning_label: Label = $"../UI/WarningLabel" # Ссылка на нашу красную надпись

const MAX_SLOTS: int = 5 

# Переменная для хранения ссылки на активный таймер (чтобы они не накладывались друг на друга)
var warning_timer: SceneTreeTimer = null

func _ready() -> void:
	for i in range(MAX_SLOTS):
		create_empty_slot()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		try_interact()

func try_interact() -> void:
	if raycast.is_colliding():
		var collider = raycast.get_collider()
		var item = collider.get_parent()
		
		if item is Interactable:
			# Пытаемся добавить в UI. Если функция вернула true — предмет удаляется
			if add_item_to_ui(item.item_icon):
				item.interact()
				if item.item_name == "Flash":
					flash.visible = true
				else: flash.visible = false
			else:
				# Если вернула false (инвентарь полон) — показываем красную надпись
				show_warning("Нет места в инвентаре!")

# Функция для вывода предупреждения
func show_warning(text: String) -> void:
	warning_label.text = text
	warning_label.visible = true # Показываем надпись
	
	# Создаем таймер внутри кода на 2 секунды
	# (Используем метод, который автоматически уничтожает таймер после завершения)
	await get_tree().create_timer(2.0).timeout
	
	# Спустя 2 секунды прячем надпись обратно
	warning_label.visible = false

# ==========================================
# ЛОГИКА UI (ИНВЕНТАРЬ)
# ==========================================
func create_empty_slot() -> void:
	var slot_panel = PanelContainer.new()
	slot_panel.custom_minimum_size = Vector2(64, 64)
	
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.0, 0.0, 0.0, 0.6)
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.8, 0.8, 0.8, 0.7)
	slot_panel.add_theme_stylebox_override("panel", style)
	
	var icon_rect = TextureRect.new()
	icon_rect.name = "Icon"
	icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	
	slot_panel.add_child(icon_rect)
	inventory_list.add_child(slot_panel)

# Изменили функцию: теперь она возвращает bool (true/false)
func add_item_to_ui(icon: Texture2D) -> bool:
	if icon == null:
		print("У предмета нет 2D-иконки в настройках!")
		return false
		
	for slot_panel in inventory_list.get_children():
		var icon_rect: TextureRect = slot_panel.get_node("Icon")
		
		if icon_rect.texture == null:
			icon_rect.texture = icon
			return true # Предмет успешно добавлен, возвращаем true
			
	print("Инвентарь полон!")
	return false # Свободных мест нет, возвращаем false
