extends BaseWindow

signal open_txt_requested(file_title: String, file_text: String)

func _on_button_pressed() -> void:
	open_txt_requested.emit("info.txt", "This game critiques how tech companies push AI agents as an inevitable revolution, convincing us we have to rely on them just to keep up. For me, the real revolution is choosing to keep learning and refusing to take the easy path")

func _on_button_2_pressed() -> void:
	open_txt_requested.emit("HelpTask4.txt", "TASK 4 - TERMINAL GUIDE\n\nTo test the code (Reward: 10 pts):\n1. Open the Terminal.\n2. Go to the folder \n(e.g., cd C:\\Users\\Jammer\\Desktop\\tasks\\NAMEOFTASK)\n3. Run the script: python main.py\n\nIf the path is correct, the program will start.")

func _on_button_3_pressed() -> void:
	open_txt_requested.emit("HelpTask1_2_3.txt", "For Task 1: Move with A and D, and shoot the mail with Space. Deliver 20 mails to moving targets.\n\nFor Task 2: Destroy 20 corrupted mails by hovering over them and pressing Left Click.\n\nFor Task 3: Navigate with WASD and find 5 lost mails.")
