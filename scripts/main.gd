extends Control

@onready var taskScene = preload("res://scenes/task.tscn")
@onready var vBox = $UI/ScrollContainer/VBoxContainer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var dir_path := "user://savinguserdata"
	if !DirAccess.dir_exists_absolute(dir_path):
		DirAccess.make_dir_recursive_absolute(dir_path)
	
	$Sprite2D/AnimationPlayer.play("idle")
	$UI/ScrollContainer/VBoxContainer/add.pressed.connect(add_task)
	##Managing Window Settings
	#get window 
	var window = get_window()
	#Transparency setup
	get_viewport().transparent_bg = true
	window.transparent = true
	#Window shape
	window.borderless = true
	window.always_on_top = true
	window.unresizable = false
	#calculating window position
	var usable_rect = DisplayServer.screen_get_usable_rect()
	
	window.position.x = usable_rect.end.x - window.size.x
	window.position.y = usable_rect.end.y - window.size.y
	show_info()
	check_time()
	Task.save_log()
	
	
	
	
	
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	check_time()

func add_task():
	var taskInstance = taskScene.instantiate()
	vBox.add_child(taskInstance)
	



##Time Managing Tasks
func check_time():
	var now = Time.get_datetime_dict_from_system()
	var timeSeconds = now.get("hour")*3600 + now.get("minute")*60 + now.get("second")
	if now.get("month") * 100 + now.get("day") != Task.last_day:
		Task.save_log()
		Task.last_day = now.get("month") * 100 + now.get("day")
		Task.day_count += 1
		Task.task_completed = 0
		for task in vBox.get_children():
			if task is Task:
				task.reset_complete()
	
	for task in vBox.get_children():
		if task is Task:
			if !task.is_completed() and !task.reminding:
				var t = task.get_timeReminder()
				if timeSeconds >= t and timeSeconds <= t+60:  
					task.reminding = true
					remind(task)
	
	

func remind(task: Task):
	while(true): 
		$Reminder.visible = true
		$Reminder/Label.text = task.get_title()
		$Reminder/reminder_anim.play("fade_out")
		$Reminder/meow.play()
		for I in range(0,100,1):
			await get_tree().create_timer(task.get_timeInterval()*0.01).timeout
			if task.is_completed():
				break
		if task.is_completed():
			break
	print("loop broke")	
	$Reminder.visible = false
	





func _on_area_2d_input_event(_viewport: Node, _event: InputEvent, shape_idx: int) -> void:
	if Input.is_action_just_released("mouseLeft"):
		if !$log2.visible and !$user.visible:
			$UI.visible = !$UI.visible
		



# user stuff
func _on_info_pressed() -> void:
	show_info()

func show_info():
	var infoMessage: String = "Hello! 
	\n Welcome to Miao, 
	\n an app designed to send you reminders 
	\n to do important things 
	\n like eating, sleeping, all that good stuff!
	\n
	\n To start:
	\n \t 1. Create a Task with 
	\n \t the plus button at the top! 
	\n \t 1. Write in a Task name e.g Eat Dinner
	\n \t 2. Add a \' Snooze Time \' 
	\n \t \t That's just the time interval 
	\n \t \t it takes to repeat (if not completed)
	\n \t 3. Add a scheduled time for the Reminder 
	\n \t to send e.g 17:30 
	\n \t\t (Everything is in Military time)!
	\n \t 4. Mark complete with the complete 
	\n \t button once you're done! 
	\n
	\n To leave this message,
	\n just press the little info icon to the side. 
	\n If you ever need this message, 
	\n just press the info icon again!
	\n
	\n Also, if the big thinking bubble is annoying, 
	\n just press the cat to hide it! 
	\n
	\n To delete a task, press the X button. 
	\n
	\n At the end of each session PLEASE press 
	\n the fish button to provide user feedback! 
	\n
	\n \t Thanks and much love,
	\n \t \t august
	"
	
	$user/ScrollContainer/Label.text = infoMessage
	$user.visible = !$user.visible
	$UI.visible = !$user.visible
	$log2.visible = false




func _on_button_pressed() -> void:
	get_tree().quit()


func _on_log_pressed() -> void:
	var logMessage = "\n Please select and copy the below text then paste in the form where it asks \" Paste Log \" : \n" + open_log()
	$log2/ScrollContainer/RichTextLabel.text = logMessage
	$log2.visible = !$log2.visible
	$UI.visible = !$log2.visible
	$user.visible = false
	

func open_log():
	var text := "No log for this session yet."
	if Task.TASK_LOG != "" and FileAccess.file_exists(Task.TASK_LOG):
		var file = FileAccess.open(Task.TASK_LOG, FileAccess.READ)
		if file != null:
			text = file.get_as_text()
			file.close()
	return text
