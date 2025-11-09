extends Control

const Cell = preload("res://Scenes/cell.tscn")

@export_enum("Human", "AI") var play_with : String = "AI"
@onready var audio_player = $AudioStreamPlayer

var cells : Array = []
var turn : int = 0
var is_game_end : bool = false
var marked = []

func _ready():
	for cell_count in range(9):
		var cell = Cell.instantiate()
		cell.main = self
		$Cellls.add_child(cell)
		cells.append(cell)
		cell.cell_updated.connect(_on_cell_updated)

func _on_cell_updated(cell):
	randomize()
	var match_result = check_match()
	
#	marked.append(cell)
#	if marked.size() > 5:
#		cells[marked[0]].value = ""
#		cells[marked[0]].text = ""
#		marked.erase(0)
	
	if match_result:
		is_game_end = true
		start_win_animation(match_result)
	elif play_with == "AI"  and turn == 1:
		var ai_cell = cells[randi() % cells.size()]
		if ai_cell.cell_value == "":
			ai_cell.draw_cell()
		else:
			_on_cell_updated(cell)

func _on_restart_button_pressed():
	audio_player.play()
	get_tree().reload_current_scene()

func check_match():
	var symbols = ["X","O"]
	for symbol in symbols:
		# BUSCA NAS LINHAS SE TRÊS CÉLULAS CONSECUTIVAS TÊM O MESMO VALOR
		for h in range(3):
			if cells[0+3*h].cell_value == symbol and cells[1+3*h].cell_value == symbol and cells[2+3*h].cell_value == symbol:
				return [symbol, 1+3*h, 2+3*h, 3+3*h]
		# BUSCA NAS COLUNAS SE TRÊS CÉLULAS CONSECUTIVAS TÊM O MESMO VALOR
		for v in range(3):
			if cells[0+v].cell_value == symbol and cells[3+v].cell_value == symbol and cells[6+v].cell_value == symbol:
				return [symbol, 1+v, 4+v, 7+v]
		# BUSCA NA DIAGONAL DECRESCENTE SE TRÊS CÉLULAS CONSECUTIVAS TÊM O MESMO VALOR
		if cells[0].cell_value == symbol and cells[4].cell_value == symbol and cells[8].cell_value == symbol:
				return [symbol, 1, 5, 9]
		# BUSCA NA DIAGONAL CRESCENTE SE TRÊS CÉLULAS CONSECUTIVAS TÊM O MESMO VALOR
		if cells[2].cell_value == symbol and cells[4].cell_value == symbol and cells[6].cell_value == symbol:
				return [symbol, 3, 5, 7]

	var full = true
	for cell in cells:
		if cell.cell_value == "":
			full = false
	if full : return["Draw", 0, 0, 0]

func start_win_animation(match_result: Array):
	var color : Color
	
	if match_result[0] == "X":
		color = Color.BLUE
	elif match_result[0] == "O":
		color = Color.RED
	
	for c in range(3):
		cells[match_result[c+1]-1].glow(color)
