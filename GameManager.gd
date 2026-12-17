extends Node

signal new_mail_arrived(unread_count: int)
signal attachment_downloaded(file_type: String) 
signal task_completed(task_id: int)
var current_day: int = 1
var is_day_active: bool = false
var elapsed_work_seconds: float = 0.0
const WORK_DAY_DURATION: float = 480.0 
var inbox_mails: Array[Dictionary] = []
var used_ai_today: bool = false
var completed_tasks_today: Array[int] = []
var has_extracted_zip_today: bool = false # Γίνεται true μόλις κατέβει / ξεζιπαριστεί το .zip!
var all_game_mails = {
	1: {
	"id": "day1_welcome",
	"sender": "Slop@Corp.com",
	"subject": "Day 1: Welcome to the Family!",
	"body": "Welcome to the team! You picked a great day to start—we just launched Pisces AI, your new mandatory productivity companion designed to help you crush your tasks on time. Speaking of tasks, your assignments for today are attached in the zip file. Download them and finish everything before 5:00 PM. The clock is ticking, so hurry!",
	"attachment": "zip",
	"is_read": false
},
# Εναλλακτικά σενάρια 2ης μέρας
	2: {
		"id": "day2_failed",
		"sender": "Slop@Corp.com",
		"subject": "Day 2: Failed",
		"body": "Alert! We noticed that you did not finish your tasks. Use our agent a bit more to help you put things together. Here is the zip file for today's tasks.",
		"attachment": "zip",
		"is_read": false
},
	
	3: {
		"id": "day2_congrats_no_ai",
		"sender": "Slop@Corp.com",
		"subject": "Day 2: Congratulations, but...",
		"body": "You finished all your tasks right on time—great job! However, we noticed that you did it without using our Pisces AI. We wonder how much more productive you could become by using it—it will help you become a truly valuable member. Here is the zip file for today's tasks.",
		"attachment": "zip",
		"is_read": false
	},
	
	4: {
		"id": "day2_congrats_ai",
		"sender": "Slop@Corp.com",
		"subject": "Day 2: Congratulations!",
		"body": "You finished all your tasks right on time—great job! We also see that you're using our Pisces AI. Thanks for all your focus. Here is the zip file for today's tasks.",
		"attachment": "zip",
		"is_read": false
	},

	# Εναλλακτικά σενάρια 3ης μέρας
	5: {
		"id": "day3_failed",
		"sender": "Slop@Corp.com",
		"subject": "Day 3: Failed",
		"body": "Alert! We noticed that you did not finish your tasks. Use our agent a bit more to help you put things together. Here is the zip file for today's tasks.",
		"attachment": "zip",
		"is_read": false
	},
	
	6: {
		"id": "day3_congrats_no_ai",
		"sender": "Slop@Corp.com",
		"subject": "Day 3: Congratulations, but...",
		"body": "You finished all your tasks right on time—great job! However, we noticed that you did it without using our Pisces AI. We wonder how much more productive you could become by using it—it will help you become a truly valuable member. Here is the zip file for today's tasks.",
		"attachment": "zip",
		"is_read": false
	},
	
	7: {
		"id": "day3_congrats_ai",
		"sender": "Slop@Corp.com",
		"subject": "Day 3: Congratulations!",
		"body": "You finished all your tasks right on time—great job! We also see that you're using our Pisces AI. Thanks for all your focus. Here is the zip file for today's tasks.",
		"attachment": "zip",
		"is_read": false
	},

	# Εναλλακτικά σενάρια 4ης μέρας (Τελική απόφαση / Συμβόλαιο)
	8: {
		"id": "day4_failed",
		"sender": "Slop@Corp.com",
		"subject": "Day 4: Failed — Final Warning",
		"body": "Alert! We noticed that you did not finish your tasks. This will be your last day unless you agree to use our AI agent. Download the contract and either accept or refuse it.",
		"attachment": "contract",
		"is_read": false
	},
	
	9: {
		"id": "day4_congrats_no_ai",
		"sender": "Slop@Corp.com",
		"subject": "Day 4: Congratulations, but...",
		"body": "You finished all your tasks right on time—great job! However, we noticed that you still refuse to use our Pisces AI. Because of this, today is your last day here unless you agree to adopt it. Download the contract and either accept or refuse it.",
		"attachment": "contract",
		"is_read": false
	},
	
	10: {
		"id": "day4_congrats_ai",
		"sender": "Slop@Corp.com",
		"subject": "Day 4: Congratulations & Promotion!",
		"body": "You finished all your tasks right on time—great job! We see that you're embracing our Pisces AI, and we thank you for all your focus. Enjoy your promotion! Download the contract and either accept or refuse it.",
		"attachment": "contract",
		"is_read": false
	}
	}


var pending_mail_id: int = 1 # Αποθηκεύει ποιο mail θα έρθει μόλις πατήσει Login!

func _ready() -> void:
	# Μόλις ξεκινάει το παιχνίδι (Day 1), έρχεται το mail 1
	deliver_mail_by_id(1)

# 1. Καλείται όταν πατάς "OK - Go to Next Day" στο pop-up του Desktop
func advance_to_next_day() -> void:
	# Υπολογίζουμε ΠΡΩΤΑ το σωστό mail με βάση τι έκανε ο παίκτης τη μέρα που μόλις τελείωσε!
	pending_mail_id = evaluate_next_day_mail_id()
	
	# Προχωράμε στη νέα μέρα και μηδενίζουμε τα flags της προηγούμενης
	current_day += 1
	is_day_active = false
	elapsed_work_seconds = 0.0
	used_ai_today = false
	completed_tasks_today.clear()
	has_extracted_zip_today = false

# 2. Καλείται όταν πατάς "Login" στο MainMenu
func start_new_day() -> void:
	elapsed_work_seconds = 0.0
	is_day_active = true
	
	# Αν είναι από Day 2 και πάνω, στέλνει το mail που υπολογίστηκε!
	if current_day > 1:
		deliver_mail_by_id(pending_mail_id)

# 3. Διαλέγει το σωστό σενάριο (2-4 για Day 2, 5-7 για Day 3, 8-10 για Day 4)
func evaluate_next_day_mail_id() -> int:
	var next_day = current_day + 1
	if next_day < 2 or next_day > 4:
		return -1
		
	var base_id = (next_day - 2) * 3 + 2 # Day 2 -> 2, Day 3 -> 5, Day 4 -> 8
	var finished_all = completed_tasks_today.size() >= 4
	
	if not finished_all:
		return base_id          # 2, 5 ή 8 (Failed)
	elif not used_ai_today:
		return base_id + 1      # 3, 6 ή 9 (Congrats, but no AI)
	else:
		return base_id + 2      # 4, 7 ή 10 (Congrats + AI)

# 4. Στέλνει το συγκεκριμένο mail από το all_game_mails και ενημερώνει για unread!
func deliver_mail_by_id(mail_id: int) -> void:
	if all_game_mails.has(mail_id):
		inbox_mails.push_front(all_game_mails[mail_id].duplicate())
		emit_unread_status()

# --- ΡΟΛΟΙ ---
func get_formatted_clock() -> String:
	var total_minutes = int(elapsed_work_seconds) # 1 sec = 1 game minute
	var current_hour = 9 + int(total_minutes / 60)
	var current_minute = total_minutes % 60
	
	if current_hour >= 17:
		return "17:00"
	return "%02d:%02d" % [current_hour, current_minute]
# --- ΔΙΑΧΕΙΡΙΣΗ UNREAD MAILS ---
func mark_as_read(index: int) -> void:
	if index >= 0 and index < inbox_mails.size():
		inbox_mails[index]["is_read"] = true
		emit_unread_status()

func get_unread_count() -> int:
	var count = 0
	for mail in inbox_mails:
		if not mail["is_read"]:
			count += 1
	return count

func emit_unread_status() -> void:
	new_mail_arrived.emit(get_unread_count())

# --- ΔΙΑΧΕΙΡΙΣΗ TASKS ---
func complete_task(task_id: int) -> void:
	if task_id not in completed_tasks_today:
		completed_tasks_today.append(task_id)
		task_completed.emit(task_id)
