extends BaseWindow

signal task_4_completed

@onready var scroll_container: ScrollContainer = $ScrollContainer
@onready var output_label: Label = $ScrollContainer/VBoxContainer/OutputLabel
@onready var input_row: HBoxContainer = $ScrollContainer/VBoxContainer/InputRow
@onready var prompt_label: Label = $ScrollContainer/VBoxContainer/InputRow/PromptLabel
@onready var command_input: LineEdit = $ScrollContainer/VBoxContainer/InputRow/CommandInput

# --- ΣΥΣΤΗΜΑ ΑΡΧΕΙΩΝ ---
var current_path: String = "C:\\Users\\Jammer"
var virtual_fs = {
	"C:\\Users\\Jammer": ["Desktop"],
	"C:\\Users\\Jammer\\Desktop": ["tasks", "information"],
	"C:\\Users\\Jammer\\Desktop\\tasks": ["TASK1.apk", "TASK2.apk", "TASK3.apk", "TASK4.py", "to_do.txt"],
	"C:\\Users\\Jammer\\Desktop\\information": ["HelpTask1_2_3.txt", "HelpTask4.txt", "Info"]
}

# --- ΜΕΤΑΒΛΗΤΕΣ ΓΙΑ ΤΟ ASCII SNAKE ---
var is_playing_snake: bool = false
var waiting_to_start_snake: bool = false
var snake_timer: Timer
const GRID_W: int = 16
const GRID_H: int = 6
const TARGET_SCORE: int = 10

var snake_body: Array[Vector2i] = []
var snake_dir: Vector2i = Vector2i.RIGHT
var next_dir: Vector2i = Vector2i.RIGHT
var apple_pos: Vector2i = Vector2i.ZERO
var score: int = 0
var is_endless_mode: bool = false

func _ready() -> void:
	super._ready()
	output_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	
	var mono_font = SystemFont.new()
	mono_font.font_names = PackedStringArray(["Consolas", "Lucida Console", "Courier New", "Monospace"])
	output_label.add_theme_font_override("font", mono_font)
	prompt_label.add_theme_font_override("font", mono_font)
	command_input.add_theme_font_override("font", mono_font)
	
	snake_timer = Timer.new()
	snake_timer.wait_time = 0.40
	snake_timer.timeout.connect(_on_snake_tick)
	add_child(snake_timer)
	
	output_label.text = "SlopOS Command Prompt [Version 10.0.19045]\n(c) Slop Corp. All rights reserved.\n\nType help/ for available commands.\n"
	update_prompt()
	
	command_input.call_deferred("grab_focus")
	command_input.text_submitted.connect(_on_command_submitted)
	
	scroll_container.gui_input.connect(_on_terminal_clicked)
	output_label.gui_input.connect(_on_terminal_clicked)
# ==========================================
# ΕΛΕΓΧΟΣ ΠΛΗΚΤΡΩΝ (SPACE / W, A, S, D & ESC)
# ==========================================
func _input(event: InputEvent) -> void:
	if not is_playing_snake:
		return
		
	if event is InputEventKey and event.pressed and not event.echo:
		if waiting_to_start_snake:
			if event.keycode in [KEY_SPACE, KEY_ENTER, KEY_W, KEY_A, KEY_S, KEY_D]:
				match event.keycode:
					KEY_W:
						snake_dir = Vector2i.UP
						next_dir = Vector2i.UP
					KEY_S:
						snake_dir = Vector2i.DOWN
						next_dir = Vector2i.DOWN
					KEY_A:
						snake_dir = Vector2i.LEFT
						next_dir = Vector2i.LEFT
					KEY_D:
						snake_dir = Vector2i.RIGHT
						next_dir = Vector2i.RIGHT
						
				waiting_to_start_snake = false
				render_snake_frame()
				snake_timer.start()
				get_viewport().set_input_as_handled()
			elif event.keycode == KEY_ESCAPE:
				end_snake_game(false, "Process terminated by user.")
				get_viewport().set_input_as_handled()
			return
			
		match event.keycode:
			KEY_W:
				if snake_dir != Vector2i.DOWN:
					next_dir = Vector2i.UP
				get_viewport().set_input_as_handled()
			KEY_S:
				if snake_dir != Vector2i.UP:
					next_dir = Vector2i.DOWN
				get_viewport().set_input_as_handled()
			KEY_A:
				if snake_dir != Vector2i.RIGHT:
					next_dir = Vector2i.LEFT
				get_viewport().set_input_as_handled()
			KEY_D:
				if snake_dir != Vector2i.LEFT:
					next_dir = Vector2i.RIGHT
				get_viewport().set_input_as_handled()
			KEY_ESCAPE:
				end_snake_game(false, "Process terminated by user.")
				get_viewport().set_input_as_handled()
func _on_terminal_clicked(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and not is_playing_snake:
		command_input.grab_focus()
# ==========================================
# ΕΚΚΙΝΗΣΗ & ΑΠΕΙΚΟΝΙΣΗ ASCII SNAKE
# ==========================================
func start_snake_game(endless: bool = false) -> void:
	is_playing_snake = true
	waiting_to_start_snake = true
	is_endless_mode = endless
	input_row.hide()
	command_input.release_focus()
	scroll_container.scroll_vertical = 0
	
	score = 0
	snake_dir = Vector2i.RIGHT
	next_dir = Vector2i.RIGHT
	snake_body = [Vector2i(GRID_W / 2, GRID_H / 2)]
	spawn_apple()
	
	render_snake_frame()

func render_snake_frame() -> void:
	var header = ""
	if waiting_to_start_snake:
		header = "READY! Press [SPACE] or [W/A/S/D] to start! (ESC: Quit)\n"
	elif is_endless_mode:
		header = "ENDLESS MODE | WASD: Move | ESC: Quit | Apples: " + str(score) + "\n"
	else:
		header = "RUNNING: TASK4.py | WASD: Move | ESC: Quit | Apples: " + str(score) + "/" + str(TARGET_SCORE) + "\n"
		
	var board = header + "+" + "--".repeat(GRID_W) + "+\n"
	
	for y in range(GRID_H):
		var row_str = "|"
		for x in range(GRID_W):
			var pos = Vector2i(x, y)
			if pos in snake_body:
				row_str += "0 "
			elif pos == apple_pos:
				row_str += "* "
			else:
				row_str += ". "
		board += row_str + "|\n"
		
	board += "+" + "--".repeat(GRID_W) + "+"
	output_label.text = board

func end_snake_game(won: bool, message: String) -> void:
	snake_timer.stop()
	is_playing_snake = false
	waiting_to_start_snake = false
	
	output_label.text += "\n\n" + message + "\n"
	
	if won:
		if 4 not in GameManager.completed_tasks_today:
			GameManager.completed_tasks_today.append(4)
		task_4_completed.emit()
		output_label.text += "[UNLOCKED] Endless Mode! Type 'python TASK4.py --endless' to play past 10 points!\n"
		
	is_endless_mode = false
	input_row.show()
	command_input.grab_focus()
	await get_tree().process_frame
	scroll_container.scroll_vertical = int(scroll_container.get_v_scroll_bar().max_value)

# ==========================================
# ΛΟΓΙΚΗ TERMINAL
# ==========================================
func update_prompt() -> void:
	prompt_label.text = current_path + ">"

func print_line(text: String) -> void:
	output_label.text += "\n" + text
	await get_tree().process_frame
	scroll_container.scroll_vertical = int(scroll_container.get_v_scroll_bar().max_value)

func _on_command_submitted(raw_cmd: String) -> void:
	if is_playing_snake:
		return
		
	var cmd = raw_cmd.strip_edges()
	command_input.clear()
	command_input.grab_focus() # 3. Κρατάει τον κέρσορα ενεργό μετά το Enter!
	print_line(current_path + ">" + cmd)
	
	if cmd == "":
		return
		
	var lower_cmd = cmd.to_lower()
	
	if lower_cmd == "help/" or lower_cmd == "help":
		print_line("""Available commands:
  cd <path>        - Change directory (e.g. cd C:\\Users\\Jammer\\Desktop\\tasks)
  dir              - List folders and files in current directory
  python nameOfFile.py   - Execute Python script in current directory
  cls              - Clear terminal screen""")
	elif lower_cmd == "cls":
		output_label.text = ""
	elif lower_cmd == "dir":
		show_directory_contents()
	elif lower_cmd.begins_with("cd "):
		handle_cd_command(cmd.substr(3))
	elif lower_cmd == "cd":
		print_line(current_path)
	elif lower_cmd == "python task4.py" or lower_cmd == "python main.py":
		handle_python_command()
	elif lower_cmd == "python task4.py --endless" or lower_cmd == "python main.py --endless":
		if 4 in GameManager.completed_tasks_today and current_path == "C:\\Users\\Jammer\\Desktop\\tasks":
			start_snake_game(true)
		elif current_path != "C:\\Users\\Jammer\\Desktop\\tasks":
			print_line("No file or directory")
		else:
			print_line("Access Denied: Complete the 10-point benchmark first!")
	else:
		print_line("No file or directory")

func handle_cd_command(target: String) -> void:
	var clean_target = target.strip_edges().trim_prefix("\"").trim_suffix("\"")
	
	if clean_target == "\\" or clean_target == "/":
		current_path = "C:\\Users\\Jammer"
		update_prompt()
		return
		
	if clean_target == "..":
		if current_path != "C:\\Users\\Jammer":
			var last_slash = current_path.rfind("\\")
			if last_slash != -1:
				current_path = current_path.substr(0, last_slash)
				update_prompt()
		return
	
	clean_target = clean_target.replace("/", "\\").trim_suffix("\\")
	var candidate_path: String = ""
	
	if clean_target.to_lower().begins_with("c:\\"):
		candidate_path = clean_target
	elif clean_target.to_lower().begins_with("desktop"):
		candidate_path = "C:\\Users\\Jammer\\" + clean_target
	else:
		candidate_path = current_path + "\\" + clean_target
	
	var found_exact_path = ""
	for valid_path in virtual_fs.keys():
		if valid_path.to_lower() == candidate_path.to_lower():
			found_exact_path = valid_path
			break
			
	if found_exact_path == "":
		print_line("No file or directory")
		return
		
	if found_exact_path == "C:\\Users\\Jammer\\Desktop\\tasks" and not GameManager.has_extracted_zip_today:
		print_line("No file or directory")
		return
		
	current_path = found_exact_path
	update_prompt()

func show_directory_contents() -> void:
	if current_path == "C:\\Users\\Jammer\\Desktop\\tasks" and not GameManager.has_extracted_zip_today:
		print_line("No file or directory")
		return
		
	var items: Array = virtual_fs.get(current_path, [])
	print_line(" Directory of " + current_path + "\n")
	for item in items:
		if current_path == "C:\\Users\\Jammer\\Desktop" and item == "tasks" and not GameManager.has_extracted_zip_today:
			continue
		print_line("   " + item)

func handle_python_command() -> void:
	if current_path == "C:\\Users\\Jammer\\Desktop\\tasks" and GameManager.has_extracted_zip_today:
		start_snake_game(false)
	else:
		print_line("No file or directory")

func spawn_apple() -> void:
	while true:
		var candidate = Vector2i(randi_range(0, GRID_W - 1), randi_range(0, GRID_H - 1))
		if candidate not in snake_body:
			apple_pos = candidate
			break

func _on_snake_tick() -> void:
	if not is_playing_snake:
		return
		
	snake_dir = next_dir
	var new_head = snake_body[0] + snake_dir
	
	if new_head.x < 0 or new_head.x >= GRID_W or new_head.y < 0 or new_head.y >= GRID_H:
		end_snake_game(false, "GAME OVER! You hit the wall.")
		return
		
	if new_head in snake_body:
		end_snake_game(false, "GAME OVER! You bit yourself.")
		return
		
	snake_body.insert(0, new_head)
	
	if new_head == apple_pos:
		score += 1
		if not is_endless_mode and score >= TARGET_SCORE:
			render_snake_frame()
			end_snake_game(true, "SUCCESS! 10/10 apples collected. TASK4.py passed!")
			return
		spawn_apple()
	else:
		snake_body.pop_back()
		
	render_snake_frame()
