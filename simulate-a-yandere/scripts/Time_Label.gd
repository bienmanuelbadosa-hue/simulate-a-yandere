extends Label

func _ready() -> void:
	Clock.minute_changed.connect(update_text)
	update_text()

func update_text() -> void:
	text = "%s  %s\n%s" % [Clock.get_day_name(), Clock.get_time_text(), Clock.period]
