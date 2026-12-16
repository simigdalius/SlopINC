extends BaseWindow

@onready var mail_list: VBoxContainer = $VBoxContainer
var expanded_index: int = -1 # Κρατάει ποιο mail είναι ανοιχτό τώρα (-1 = κανένα)

func _ready() -> void:
	super._ready()
	refresh_inbox_ui()

func refresh_inbox_ui() -> void:
	for child in mail_list.get_children():
		child.queue_free()
	
	for i in range(GameManager.inbox_mails.size()):
		var mail_data = GameManager.inbox_mails[i]
		var is_expanded = (i == expanded_index)
		
		var panel = PanelContainer.new()
		panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		panel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		
		var style = StyleBoxFlat.new()
		style.bg_color = Color("b07f33ff") if not mail_data["is_read"] else Color("#1e2d35")
		style.border_color = Color("5b5f19ff")
		style.set_border_width_all(2)
		style.set_corner_radius_all(4)
		style.content_margin_left = 15
		style.content_margin_right = 15
		style.content_margin_top = 12
		style.content_margin_bottom = 12
		panel.add_theme_stylebox_override("panel", style)
		
		# Εσωτερικό VBoxContainer για να μπαίνει το κουμπί ΚΑΤΩ από το κείμενο
		var content_vbox = VBoxContainer.new()
		content_vbox.add_theme_constant_override("separation", 10)
		content_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		
		var label = Label.new()
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.add_theme_font_size_override("font_size", 20)
		label.add_theme_color_override("font_color", Color.WHITE)
		label.add_theme_color_override("font_outline_color", Color.BLACK)
		label.add_theme_constant_override("outline_size", 4)
		
		var prefix = "[NEW] " if not mail_data["is_read"] else ""
		if is_expanded:
			label.text = prefix + mail_data["subject"] + "\n\n" + mail_data["body"]
		else:
			label.text = prefix + mail_data["subject"]
			
		content_vbox.add_child(label)
		
		# --- ΚΟΥΜΠΙ DOWNLOAD (Εμφανίζεται ΜΟΝΟ όταν ανοίξει το mail και υπάρχει attachment) ---
		var attachment_type = mail_data.get("attachment", "")
		if is_expanded and attachment_type != "":
			var is_already_downloaded = mail_data.get("is_downloaded", false)
			
			var dl_btn = Button.new()
			dl_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			dl_btn.add_theme_font_size_override("font_size", 18)
			
			# --- ΣΤΥΛ ΚΑΙ ΧΡΩΜΑ ΚΟΥΜΠΙΟΥ DOWNLOAD ---
			var btn_normal = StyleBoxFlat.new()
			btn_normal.bg_color = Color("#1b6b43")
			btn_normal.border_color = Color("#66e48a")
			btn_normal.set_border_width_all(2)
			btn_normal.set_corner_radius_all(4)
			btn_normal.content_margin_left = 14
			btn_normal.content_margin_right = 14
			btn_normal.content_margin_top = 6
			btn_normal.content_margin_bottom = 6
			
			var btn_hover = btn_normal.duplicate()
			btn_hover.bg_color = Color("#258f5a")
			
			var btn_disabled = btn_normal.duplicate()
			btn_disabled.bg_color = Color("#2c3833")
			btn_disabled.border_color = Color("#5a6e65")
			
			dl_btn.add_theme_stylebox_override("normal", btn_normal)
			dl_btn.add_theme_stylebox_override("hover", btn_hover)
			dl_btn.add_theme_stylebox_override("pressed", btn_hover)
			dl_btn.add_theme_stylebox_override("disabled", btn_disabled)
			
			dl_btn.add_theme_color_override("font_color", Color.WHITE)
			dl_btn.add_theme_color_override("font_hover_color", Color.WHITE)
			dl_btn.add_theme_color_override("font_disabled_color", Color("#a0b0a8"))
			dl_btn.add_theme_color_override("font_outline_color", Color.BLACK)
			dl_btn.add_theme_constant_override("outline_size", 3)
			
			# Έλεγχος αν έχει ήδη κατέβει στο παρελθόν!
			if is_already_downloaded:
				dl_btn.text = "Downloaded!"
				dl_btn.disabled = true
				dl_btn.mouse_default_cursor_shape = Control.CURSOR_ARROW
			else:
				dl_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
				if attachment_type == "zip":
					dl_btn.text = "Download tasks.zip"
				elif attachment_type == "contract":
					dl_btn.text = "Download Contract"
					
				dl_btn.pressed.connect(func():
					mail_data["is_downloaded"] = true # Αποθηκεύεται μόνιμα στο email!
					GameManager.attachment_downloaded.emit(attachment_type)
					dl_btn.text = "Downloaded!"
					dl_btn.disabled = true
					dl_btn.mouse_default_cursor_shape = Control.CURSOR_ARROW
				)
				
			content_vbox.add_child(dl_btn)
			
		panel.add_child(content_vbox)
		
		panel.gui_input.connect(func(event: InputEvent):
			if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				_on_mail_item_clicked(i)
		)
		
		mail_list.add_child(panel)

func _on_mail_item_clicked(index: int) -> void:
	if expanded_index == index:
		expanded_index = -1
	else:
		expanded_index = index
	
	if not GameManager.inbox_mails[index]["is_read"]:
		GameManager.mark_as_read(index)
	
	refresh_inbox_ui()
