extends CanvasLayer

func _ready()  -> void:
	self.get_child(0).size = get_window().size 
	
func become_host():
	print("Attempting to assume control")
	MultiplayerManager.become_host()
	self.hide()

func join():
	print("Attempting to maintain subservience")
	MultiplayerManager.join()
	self.hide()
