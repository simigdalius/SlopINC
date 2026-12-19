extends BaseWindow # ή extends Node2D, ό,τι έχεις ήδη

@onready var player: CharacterBody2D = $CharacterBody2D

@onready var collected_label: Label = $Control/Panel/Label

var files_collected: int = 0
const FILES_GOAL: int = 5

# Τα 3 disappearing areas
@onready var disap_areas: Array[Area2D] = [
	$"Disapearing area1",
	$Disarea2,
	$Dissarea3
]

func _ready() -> void:
	super._ready()
	update_collected_label()
	
	# Συνδέουμε αυτόματα τα 3 disappearing areas!
	for area in disap_areas:
		if area:
			area.body_entered.connect(_on_disap_area_entered.bind(area))
			area.body_exited.connect(_on_disap_area_exited.bind(area))

# --- DISAPPEARING AREAS (κρύβονται όταν μπαίνει ο παίκτης, ξαναεμφανίζονται όταν βγαίνει!) ---
func _on_disap_area_entered(body: Node2D, area: Area2D) -> void:
	if body == player:
		var tween := create_tween()
		tween.tween_property(area, "modulate:a", 0.25, 0.2) # 0.25 = αχνό (βάλε 0.15 για πιο διάφανο ή 0.4 για πιο έντονο)

func _on_disap_area_exited(body: Node2D, area: Area2D) -> void:
	if body == player:
		var tween := create_tween()
		tween.tween_property(area, "modulate:a", 1.0, 0.2) # Επιστρέφει κανονικά
# --- COLLECT FILE ---
var collected_nodes: Array[Node] = []

func collect_file(file_node: Node) -> void:
	if file_node in collected_nodes or file_node.is_queued_for_deletion():
		return
		
	collected_nodes.append(file_node)
	file_node.queue_free()
	files_collected += 1
	update_collected_label()
	
	if files_collected >= FILES_GOAL:
		print("TASK 2 COMPLETE!")
		GameManager.complete_task(2)

func update_collected_label() -> void:
	if collected_label:
		collected_label.text = "Files collected %d/%d" % [files_collected, FILES_GOAL]

func _on_button_pressed() -> void:
	$EndOfDayPopup.hide()
