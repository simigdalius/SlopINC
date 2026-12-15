extends Node

signal new_mail_arrived(unread_count: int)
signal attachment_downloaded(file_type: String) 

var current_day: int = 1
var inbox_mails: Array[Dictionary] = []

# Όλα τα διαθέσιμα emails του παιχνιδιού ανά ημέρα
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
		"is_read": false
	}
	}

func _ready() -> void:
	# Μόλις ξεκινάει το παιχνίδι, έρχεται το mail της 1ης μέρας
	deliver_mail_for_day(1)

# Κάλεσε αυτή τη συνάρτηση όταν αλλάζει η μέρα (π.χ. GameManager.advance_to_next_day())
func advance_to_next_day() -> void:
	current_day += 1
	deliver_mail_for_day(current_day)

func deliver_mail_for_day(day: int) -> void:
	if all_game_mails.has(day):
		# Το push_front() βάζει το ΚΑΙΝΟΥΡΓΙΟ mail στην αρχή (πάνω από το παλιό!)
		inbox_mails.push_front(all_game_mails[day].duplicate())
		emit_unread_status()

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
