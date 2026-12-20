extends Control

# --- ΠΟΡΟΙ ΣΚΗΝΩΝ ---
const WINDOW_2_SCENE = preload("res://desktop/Information.tscn")
const WINDOW_3_SCENE = preload("res://desktop/mail.tscn")
const CONTRACT_WINDOW_SCENE = preload("res://desktop/contract.tscn")
const TASKS_WINDOW_SCENE = preload("res://desktop/TasksZip.tscn")
const TEXT_GENERATOR_SCENE = preload("res://desktop/helpTextgenerator.tscn")
const TERMINAL = preload("res://minigame4/terminal.tscn")
const PISCESAI = preload("res://desktop/piscesAI.tscn")
const Settings = preload("res://desktop/settings.tscn")
const MINIGAME1 = preload("res://minigame1/minigame1.tscn")
const TASK2 = preload("res://minigame2/task2.tscn")
const TASK3 = preload("res://minigame3/task3.tscn")
const CREDITS = preload("res://desktop/credits.tscn")

# --- ΕΝΕΡΓΑ ΠΑΡΑΘΥΡΑ ---
var active_window_2 = null
var active_window_3 = null
var active_text_window = null
var active_tasks_window = null
var active_contract_window = null
var active_terminal_window = null
var active_pisces_ai_window = null
var active_settings_window = null
var is_zip_extracted: bool = false
var windows : bool =false
var zip_context_menu: PopupMenu
var active_minigame1_window = null
var active_task2_window = null
var active_task3_window = null
var active_credits_window = null
# --- NODES ΤΟΥ DESKTOP ---
@onready var zip_desktop_btn = $ZipDesktopButton
@onready var contract_desktop_btn = $ContractDesktopButton

@onready var mail_alarm = $mail/messageAlarm
@onready var clock_label: Label = $ClockLabel
@onready var end_of_day_popup: Control = $EndOfDayPopup
@onready var next_day_btn: Button = $EndOfDayPopup/Button
@onready var early_finish_popup: Control = $TaskFinished # Βάλε το ακριβές όνομα του node σου!
var early_popup_shown: bool = false
const TOTAL_TASKS: int = 4

func _ready() -> void:
	$Windows_pop.hide()
	windows = false
	zip_desktop_btn.hide()
	contract_desktop_btn.hide()
	
	zip_context_menu = PopupMenu.new()
	zip_context_menu.add_item("Extract Here", 0)
	zip_context_menu.id_pressed.connect(_on_zip_context_menu_selected)
	add_child(zip_context_menu)
	
	zip_desktop_btn.gui_input.connect(_on_zip_button_gui_input)
	
	GameManager.attachment_downloaded.connect(_on_attachment_downloaded)
	GameManager.new_mail_arrived.connect(_on_mail_notification_updated)
	_on_mail_notification_updated(GameManager.get_unread_count())
	end_of_day_popup.hide()
	next_day_btn.pressed.connect(_on_next_day_pressed)
	early_finish_popup.hide()
	GameManager.task_completed.connect(_on_task_completed)
	if not GameManager.is_day_active:
		GameManager.start_new_day()

func _on_taskbar_btn_1_pressed() -> void:
	toggle_from_taskbar(active_window_3)


func _on_button_6_pressed() -> void:
	var was_closed = not is_instance_valid(active_window_2)
	active_window_2 = open_or_restore(WINDOW_2_SCENE, active_window_2, null)
	
	if was_closed and is_instance_valid(active_window_2):
		if not active_window_2.open_txt_requested.is_connected(open_text_file):
			active_window_2.open_txt_requested.connect(open_text_file)


func _on_taskbar_btn_2_pressed() -> void:
	toggle_from_taskbar(active_window_2)

# ΕΦΑΡΜΟΓΗ 3 (Pop-up κειμένου - HelpTextGenerator)
func open_text_file(file_title: String, file_text: String) -> void:
	active_text_window = open_or_restore(TEXT_GENERATOR_SCENE, active_text_window, null)
	active_text_window.set_content(file_title, file_text)

# ΕΦΑΡΜΟΓΗ 4 (Mail App)
func _on_mail_pressed() -> void:
	active_window_3 = open_or_restore(WINDOW_3_SCENE, active_window_3, null)

func _on_mail_notification_updated(unread_count: int) -> void:
	if unread_count > 0:
		mail_alarm.show()
	else:
		mail_alarm.hide()

func _on_attachment_downloaded(file_type: String) -> void:
	if file_type == "zip":
		is_zip_extracted = false
		zip_desktop_btn.text = ""
		set_button_background_image(zip_desktop_btn, "res://assets/2026-12-15-160856-Drawing 46 (3).png")
		zip_desktop_btn.show()
	elif file_type == "contract":
		contract_desktop_btn.show()


# ΚΟΙΝΕΣ ΣΥΝΑΡΤΗΣΕΙΣ ΔΙΑΧΕΙΡΙΣΗΣ ΠΑΡΑΘΥΡΩΝ
func open_or_restore(scene: PackedScene, current_win, task_btn = null) -> Node2D:
	if not is_instance_valid(current_win):
		var new_win = scene.instantiate()
		add_child(new_win)
		
		if is_instance_valid(task_btn):
			new_win.window_minimized.connect(func(_w): task_btn.show())
			new_win.tree_exited.connect(func(): task_btn.hide())
			task_btn.show()
			
		return new_win
	else:
		current_win.restore_window()
		move_child(current_win, -1)
		return current_win

func toggle_from_taskbar(current_win) -> void:
	if is_instance_valid(current_win):
		if current_win.visible:
			current_win._on_hide_window_pressed()
		else:
			current_win.restore_window()
			move_child(current_win, -1)


# ΑΡΙΣΤΕΡΟ & ΔΕΞΙ ΚΛΙΚ ΣΤΟ ZIP
func _on_zip_button_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if not is_zip_extracted:
				show_extract_warning()
			else:
				var was_closed = not is_instance_valid(active_tasks_window)
				active_tasks_window = open_or_restore(TASKS_WINDOW_SCENE, active_tasks_window, null)
				if was_closed:
					active_tasks_window.open_txt_requested.connect(open_text_file)
					active_tasks_window.open_task1_requested.connect(_on_open_task1)
					active_tasks_window.open_task2_requested.connect(_on_open_task2) 
					active_tasks_window.open_task3_requested.connect(_on_open_task3) 
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			if not is_zip_extracted:
				zip_context_menu.position = Vector2i(get_global_mouse_position())
				zip_context_menu.popup()

func _on_open_task1() -> void:
	active_minigame1_window = open_or_restore(MINIGAME1, active_minigame1_window, null)

func _on_open_task2() -> void:
	active_task2_window = open_or_restore(TASK2, active_task2_window, null)

func _on_open_task3() -> void:
	active_task3_window = open_or_restore(TASK3, active_task3_window, null)

func set_button_background_image(btn: Control, image_path: String) -> void:
	var tex = load(image_path)
	if btn is TextureButton:
		btn.texture_normal = tex
		btn.ignore_texture_size = true
		btn.stretch_mode = TextureButton.STRETCH_SCALE
	elif btn is Button:
		btn.icon = null
		var style = StyleBoxTexture.new()
		style.texture = tex
		btn.add_theme_stylebox_override("normal", style)
		btn.add_theme_stylebox_override("hover", style)
		btn.add_theme_stylebox_override("pressed", style)
		btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

func _on_zip_context_menu_selected(id: int) -> void:
	if id == 0: 
		is_zip_extracted = true
		GameManager.has_extracted_zip_today = true 
		set_button_background_image(zip_desktop_btn, "res://assets/2026-12-15-160721-Drawing 46 (3).png")
		
func show_extract_warning() -> void:
	var dialog = AcceptDialog.new()
	dialog.title = "Archive Error"
	dialog.dialog_text = "You must extract the archive first! (Right-click -> Extract Here)"
	
	# 1. Φόντο παραθύρου (#524DA9) & Crisp γωνίες (0px)
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color("#524DA9")
	panel_style.border_color = Color("#8F8FEF")
	panel_style.set_border_width_all(3)
	panel_style.set_corner_radius_all(0) # Crisp γωνίες!
	panel_style.content_margin_left = 20
	panel_style.content_margin_right = 20
	panel_style.content_margin_top = 15
	panel_style.content_margin_bottom = 15
	dialog.add_theme_stylebox_override("panel", panel_style)
	
	# 2. Στυλ κειμένου μέσα στο pop-up (Άσπρο με μαύρο #000000 outline)
	var label = dialog.get_label()
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_color_override("font_outline_color", Color("#000000"))
	label.add_theme_constant_override("outline_size", 4)
	
	# 3. Στυλ του κουμπιού "OK" (#8F8FEF φόντο, #000000 περίγραμμα & crisp γωνίες)
	var ok_btn = dialog.get_ok_button()
	ok_btn.add_theme_font_size_override("font_size", 16)
	ok_btn.add_theme_color_override("font_color", Color.WHITE)
	ok_btn.add_theme_color_override("font_outline_color", Color("#000000"))
	ok_btn.add_theme_constant_override("outline_size", 3)
	ok_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	
	var btn_normal = StyleBoxFlat.new()
	btn_normal.bg_color = Color("#8F8FEF")
	btn_normal.border_color = Color("#000000")
	btn_normal.set_border_width_all(2)
	btn_normal.set_corner_radius_all(0) # Crisp γωνίες!
	btn_normal.content_margin_left = 18
	btn_normal.content_margin_right = 18
	btn_normal.content_margin_top = 6
	btn_normal.content_margin_bottom = 6
	
	var btn_hover = btn_normal.duplicate()
	btn_hover.bg_color = Color("#524DA9")
	btn_hover.border_color = Color("#8F8FEF")
	
	ok_btn.add_theme_stylebox_override("normal", btn_normal)
	ok_btn.add_theme_stylebox_override("hover", btn_hover)
	ok_btn.add_theme_stylebox_override("pressed", btn_hover)
	ok_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	
	add_child(dialog)
	dialog.popup_centered()
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)


# CONTRACT
func _on_contract_desktop_button_pressed() -> void:
	active_contract_window = open_or_restore(CONTRACT_WINDOW_SCENE, active_contract_window, null)



# (Settings, Terminal, Pisces AI)
func _on_settings_pressed() -> void:
	active_settings_window = open_or_restore(Settings, active_settings_window, null)

func _on_terminal_pressed() -> void:
	active_terminal_window = open_or_restore(TERMINAL, active_terminal_window, null)

func _on_pisces_ai_pressed() -> void:
	active_pisces_ai_window = open_or_restore(PISCESAI, active_pisces_ai_window, null)

func _process(delta: float) -> void:
	if not GameManager.is_day_active:
		return
		
	GameManager.elapsed_work_seconds += delta
	clock_label.text = GameManager.get_formatted_clock()
	
	if GameManager.elapsed_work_seconds >= GameManager.WORK_DAY_DURATION:
		trigger_end_of_work_day()

func trigger_end_of_work_day() -> void:
	GameManager.is_day_active = false
	clock_label.text = "17:00"
	end_of_day_popup.show()
	end_of_day_popup.move_to_front() 

func _on_next_day_pressed() -> void:
	GameManager.advance_to_next_day() 
	get_tree().change_scene_to_file("res://desktop/mainmenu.tscn") 


func _on_credits_pressed() -> void:
	active_credits_window = open_or_restore(CREDITS, active_credits_window, null)

func _on_task_completed(_task_id: int) -> void:
	if GameManager.completed_tasks_today.size() >= TOTAL_TASKS and not early_popup_shown:
		early_popup_shown = true
		
		if GameManager.current_day == 2:
			
			var contract_mail_id: int = GameManager.evaluate_next_day_mail_id()
			GameManager.deliver_mail_by_id(contract_mail_id)
		else:
			
			early_finish_popup.show()
			early_finish_popup.move_to_front()


func _on_button_pressed() -> void:
	early_finish_popup.hide()

func _on_button_2_pressed() -> void:
	early_finish_popup.hide()
	early_popup_shown = false 
	GameManager.advance_to_next_day()
	get_tree().change_scene_to_file("res://desktop/mainmenu.tscn") # <-- βάλε το σωστό path αν χρειάζεται


func _on_windows_button_pressed() -> void:
	if windows==false:
		$Windows_pop.show()
		windows=true
	else:
		$Windows_pop.hide()
		windows=false
	


func _on_crd_pressed() -> void:
	active_credits_window = open_or_restore(CREDITS, active_credits_window, null)


func _on_inf_pressed() -> void:
	var was_closed = not is_instance_valid(active_window_2)
	active_window_2 = open_or_restore(WINDOW_2_SCENE, active_window_2, null)
	
	if was_closed and is_instance_valid(active_window_2):
		if not active_window_2.open_txt_requested.is_connected(open_text_file):
			active_window_2.open_txt_requested.connect(open_text_file)



func _on_pai_pressed() -> void:
	active_pisces_ai_window = open_or_restore(PISCESAI, active_pisces_ai_window, null)



func _on_ml_pressed() -> void:
	active_window_3 = open_or_restore(WINDOW_3_SCENE, active_window_3, null)



func _on_button_5_pressed() -> void:
	active_terminal_window = open_or_restore(TERMINAL, active_terminal_window, null)



func _on_stng_pressed() -> void:
	active_settings_window = open_or_restore(Settings, active_settings_window, null)


func _on_button_8_pressed() -> void:
	var dialog = AcceptDialog.new()
	dialog.title = "Access Denied"
	dialog.dialog_text = "Access Denied."
	
	# 1. Φόντο παραθύρου (#524DA9) & Crisp γωνίες (0px)
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color("#524DA9")
	panel_style.border_color = Color("#8F8FEF")
	panel_style.set_border_width_all(3)
	panel_style.set_corner_radius_all(0)
	panel_style.content_margin_left = 20
	panel_style.content_margin_right = 20
	panel_style.content_margin_top = 15
	panel_style.content_margin_bottom = 15
	dialog.add_theme_stylebox_override("panel", panel_style)
	
	# 2. Στυλ κειμένου (Άσπρο με μαύρο #000000 outline)
	var label = dialog.get_label()
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_color_override("font_outline_color", Color("#000000"))
	label.add_theme_constant_override("outline_size", 4)
	
	# 3. Στυλ κουμπιού "OK"
	var ok_btn = dialog.get_ok_button()
	ok_btn.text = "OK"
	ok_btn.add_theme_font_size_override("font_size", 16)
	ok_btn.add_theme_color_override("font_color", Color.WHITE)
	ok_btn.add_theme_color_override("font_outline_color", Color("#000000"))
	ok_btn.add_theme_constant_override("outline_size", 3)
	ok_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	
	var btn_normal = StyleBoxFlat.new()
	btn_normal.bg_color = Color("#8F8FEF")
	btn_normal.border_color = Color("#000000")
	btn_normal.set_border_width_all(2)
	btn_normal.set_corner_radius_all(0)
	btn_normal.content_margin_left = 18
	btn_normal.content_margin_right = 18
	btn_normal.content_margin_top = 6
	btn_normal.content_margin_bottom = 6
	
	var btn_hover = btn_normal.duplicate()
	btn_hover.bg_color = Color("#524DA9")
	btn_hover.border_color = Color("#8F8FEF")
	
	ok_btn.add_theme_stylebox_override("normal", btn_normal)
	ok_btn.add_theme_stylebox_override("hover", btn_hover)
	ok_btn.add_theme_stylebox_override("pressed", btn_hover)
	ok_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	
	add_child(dialog)
	dialog.popup_centered()
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		$AudioStreamPlayer.play()
