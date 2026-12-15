extends BaseWindow

@onready var title_label: Label = $TitleLabel
@onready var content_label: RichTextLabel = $RichTextLabel

func set_content(file_title: String, file_text: String) -> void:
	title_label.text = file_title
	content_label.text = file_text
