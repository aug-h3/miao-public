extends Control

class_name Task

##Static variables
static var TASK_LOG:=""
static var last_day := -1
static var day_count = 0
static var task_count = 0
static var task_completed = 0

## Scene Variables
@onready var titleInput = $TitleInput
@onready var timeIntervalInput = $TimeIntervalInput
@onready var hourInput = $TimeReminderInput/Hour
@onready var minuteInput = $TimeReminderInput/Minute
@onready var deleteButton = $DeleteButton
@onready var error = $error
@onready var checkButton = $CheckButton

## Class Variables
var title: String = "Meow! (No Title)"
var timeReminder: int 
#time calculation
var hour: int
var minute: int
var timeInterval: int = 5
var completed: bool = false
var reminding: bool =false

##Textures
var buttonDone = preload("res://assets/UI/done.png")
var taskDone = preload("res://assets/UI/taskd.png")
var buttonNotDone = preload("res://assets/UI/notdone.png")
var taskNotDone = preload("res://assets/UI/tasknd.png")


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	titleInput.text_changed.connect(update_title)
	timeIntervalInput.text_changed.connect(update_timeInterval)
	hourInput.item_selected.connect(update_hour)
	minuteInput.text_changed.connect(update_minute)
	error.pressed.connect(hideError)
	hideError()
	deleteButton.pressed.connect(delete)
	checkButton.pressed.connect(mark_complete)
	hourInput.get_popup().max_size.y = 100
	task_count +=1


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


##Completed Status 
func delete():
	reminding = true
	if(!completed):
		task_count -=1
	completed = true
	queue_free()

func mark_complete(): 
	if timeInterval == 0 or timeReminder == 0:
		sendError("Task not set yet!")
		return
	completed = true
	checkButton.texture_normal = buttonDone
	self.texture = taskDone
	$AudioStreamPlayer2D.play()
	task_completed +=1

func reset_complete():
	completed = false
	reminding = false
	checkButton.texture_normal = buttonNotDone
	self.texture = taskNotDone

static func save_log():
	if TASK_LOG == "":
		var stamp := Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")
		TASK_LOG = "user://savinguserdata/tasklog_%s.txt" % stamp
	var file = FileAccess.open(TASK_LOG, FileAccess.READ_WRITE)
	if file == null:
		file = FileAccess.open(TASK_LOG, FileAccess.WRITE)
	file.seek_end()
	file.store_line("%s,%d,%d,%d" % [last_day, day_count, task_completed, task_count])
	file.close()
	print(OS.get_user_data_dir())

##Error
func sendError(message: String):
	error.text = message
	error.visible = true

func hideError():
	error.visible = false



##UI functions
func update_title(new_text: String):
	title = new_text

func update_minute(new_text: String):
	#reminder to add error messages/ limit input
	if(new_text == ""):
		minute = 0
		set_timeReminder()
	elif(!new_text.is_valid_int()):
		sendError("Put in an integer")
		minuteInput.text = ""
	elif(int(new_text)>59 || int(new_text) < 0):
		sendError("Please input number 0-59")
		minuteInput.text = ""
	else:
		minute = int(new_text)
		set_timeReminder()

func update_hour(index: int):
	hour = index
	set_timeReminder()

func set_timeReminder():
	timeReminder = 3600*hour + minute*60 
	
func update_timeInterval(new_text:String):
	if(new_text == ""):
		timeInterval = 0
	elif (!new_text.is_valid_int()):
		sendError("Put in an integer")
		timeIntervalInput.text = ""
	elif(int(new_text)<0):
		sendError("Please input a positive number")
		timeIntervalInput.text = ""
	elif(int(new_text)>3600):
		sendError("Interval is too big")
		timeIntervalInput.text = ""
	else:
		timeInterval = int(new_text)


##Get Functions 
func get_title() -> String:
	return title

func get_timeReminder() -> int:
	return timeReminder

func get_timeInterval() -> int:
	return timeInterval


func is_completed() -> bool:
	return completed



	
