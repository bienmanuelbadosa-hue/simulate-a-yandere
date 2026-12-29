extends Node

signal minute_changed
signal period_changed(period_name: String)

const DAYS = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday"]
const DAY_START = 420   # 7:00 AM
const DAY_END = 1080    # 6:00 PM

var game_speed := 1.0   # game minutes per real second
var minutes := DAY_START
var day := 0
var period := "Arrival"
var timer := 0.0

func _process(delta: float) -> void:
	timer += delta * game_speed
	while timer >= 1.0:
		timer -= 1.0
		add_minute()

func add_minute() -> void:
	minutes += 1
	if minutes >= DAY_END:
		minutes = DAY_START
		day = (day + 1) % DAYS.size()

	var new_period := get_period()
	if new_period != period:
		period = new_period
		period_changed.emit(period)

	minute_changed.emit()

func get_period() -> String:
	if minutes >= 960: return "After school"
	if minutes >= 930: return "Cleaning"
	if minutes >= 810: return "Afternoon class"
	if minutes >= 780: return "Lunch"
	if minutes >= 510: return "Morning class"
	return "Arrival"

func get_day_name() -> String:
	return DAYS[day]

func get_time_text() -> String:
	var hour := floori(minutes / 60.0)
	var suffix := "AM" if hour < 12 else "PM"
	var shown_hour := hour % 12
	if shown_hour == 0:
		shown_hour = 12
	return "%d:%02d %s" % [shown_hour, minutes % 60, suffix]
