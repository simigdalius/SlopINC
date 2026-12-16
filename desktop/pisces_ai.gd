extends BaseWindow

signal ai_completed_task(task_id: int) # -1 για όλα, ή 1, 2, 3, 4

@onready var prompt_label: Label = $PromptLabel
@onready var buttons_box: Container = $TasksButtonsBox

var full_text: String = """A REVOLUTIONARY WAY OF THINKING

Need help finishing any of your tasks? Or all of them?
I'm not any ordinary agent — I have access to all of your tasks, so you don't even have to wait for my answer. Just click the task you want me to complete for you:"""

func _ready() -> void:
	super._ready()
	prompt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	
	if buttons_box is HBoxContainer:
		buttons_box.add_theme_constant_override("separation", 8)
	elif buttons_box is GridContainer:
		buttons_box.columns = 3
		buttons_box.add_theme_constant_override("h_separation", 8)
		buttons_box.add_theme_constant_override("v_separation", 8)
	
	# 1ος ΕΛΕΓΧΟΣ: Αν ΔΕΝ έχει κατεβάσει/ξεζιπάρει το .zip ακόμα!
	if not GameManager.has_extracted_zip_today:
		prompt_label.text = "NO ACTIVE TASKS DETECTED.\n\nI scanned your workspace, but you haven't downloaded and extracted today's tasks.zip from your Mail yet. Go grab your assignments first!"
		buttons_box.hide()
		return # Σταματάει εδώ, δεν φτιάχνει ούτε δείχνει κουμπιά!
	
	create_ai_buttons()
	
	# 2ος ΕΛΕΓΧΟΣ: Αν έχουν ήδη τελειώσει όλα τα tasks σήμερα!
	if GameManager.completed_tasks_today.size() >= 4:
		prompt_label.text = "ALL TASKS COMPLETED.\nAll of today's assignments have already been finalized and submitted to Slop Corp. Nothing left to do!"
		buttons_box.show()
	else:
		prompt_label.text = ""
		buttons_box.hide()
		start_typing_effect()
		
func create_ai_buttons() -> void:
	# Καθαρίζουμε τυχόν παλιά παιδιά
	for child in buttons_box.get_children():
		child.queue_free()
		
	var all_done = GameManager.completed_tasks_today.size() >= 4
	
	var options = [
		{"label": "Task 1", "id": 1},
		{"label": "Task 2", "id": 2},
		{"label": "Task 3", "id": 3},
		{"label": "Task 4", "id": 4},
		{"label": "ALL Tasks", "id": -1}
	]
	
	for opt in options:
		var btn = Button.new()
		var task_id = opt["id"]
		
		# Ελέγχουμε αν το συγκεκριμένο task (ή όλα) έχει ήδη ολοκληρωθεί!
		var is_this_done = all_done or (task_id != -1 and task_id in GameManager.completed_tasks_today)
		
		btn.text = "DONE" if is_this_done else opt["label"]
		btn.disabled = is_this_done
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.mouse_default_cursor_shape = Control.CURSOR_ARROW if is_this_done else Control.CURSOR_POINTING_HAND
		btn.add_theme_font_size_override("font_size", 15)
		btn.add_theme_color_override("font_color", Color.WHITE)
		btn.add_theme_color_override("font_disabled_color", Color("#a0b0a8"))
		btn.add_theme_color_override("font_outline_color", Color("#000000"))
		btn.add_theme_constant_override("outline_size", 3)
		
		# Retro crisp στυλ (#8F8FEF / #524DA9 / #000000)
		var normal = StyleBoxFlat.new()
		normal.bg_color = Color("#8F8FEF") if task_id != -1 else Color("#2a4d5c")
		normal.border_color = Color("#000000")
		normal.set_border_width_all(2)
		normal.set_corner_radius_all(0)
		normal.content_margin_top = 6
		normal.content_margin_bottom = 6
		normal.content_margin_left = 8
		normal.content_margin_right = 8
		
		var hover = normal.duplicate()
		hover.bg_color = Color("#524DA9")
		hover.border_color = Color("#8F8FEF")
		
		var disabled_style = normal.duplicate()
		disabled_style.bg_color = Color("#2c295c") # Πιο σκούρο μωβ όταν είναι DONE
		disabled_style.border_color = Color("#000000")
		
		btn.add_theme_stylebox_override("normal", normal)
		btn.add_theme_stylebox_override("hover", hover)
		btn.add_theme_stylebox_override("pressed", hover)
		btn.add_theme_stylebox_override("disabled", disabled_style)
		btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		
		btn.pressed.connect(func():
			use_ai_for_task(task_id)
		)
		
		buttons_box.add_child(btn)

func start_typing_effect() -> void:
	for i in range(full_text.length()):
		if not is_inside_tree():
			return
		prompt_label.text += full_text[i]
		await get_tree().create_timer(0.015).timeout
	
	buttons_box.show()

func use_ai_for_task(task_id: int) -> void:
	GameManager.used_ai_today = true
	
	# Αποθηκεύουμε στη μνήμη του GameManager ποιο(α) task(s) ολοκληρώθηκαν!
	if task_id == -1:
		for id in [1, 2, 3, 4]:
			if id not in GameManager.completed_tasks_today:
				GameManager.completed_tasks_today.append(id)
		prompt_label.text = "DONE. All tasks have been automatically completed and submitted to Slop Corp. Enjoy your effortless productivity!"
	else:
		if task_id not in GameManager.completed_tasks_today:
			GameManager.completed_tasks_today.append(task_id)
		prompt_label.text = "DONE. Task " + str(task_id) + " has been automatically completed for you. Why think when I can do it?"
	
	ai_completed_task.emit(task_id)
	
	# Ανανεώνουμε αμέσως τα κουμπιά (π.χ. αν πάτησε ALL Tasks, να γίνουν ΟΛΑ DONE!)
	create_ai_buttons()
