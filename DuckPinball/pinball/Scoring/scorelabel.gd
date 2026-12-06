# ScoreLabel.gd (attached to your Label node)
extends Label

func _ready() -> void:
	# Initialize with current score
	_on_score_changed(ScoreManager.score)
	# Listen for future updates
	ScoreManager.score_changed.connect(_on_score_changed)

func _on_score_changed(new_score: int) -> void:
	# Formats with leading zeros (e.g., 000450) for that classic pinball look
	text = "%06d" % new_score
