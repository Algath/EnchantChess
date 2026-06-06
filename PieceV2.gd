extends Resource

class_name PieceV2

var pv: int
var max_pv: int
var position: int
var type: DataHandler.PieceNames

func _init(type: DataHandler.PieceNames, position: int):
	
	self.type = type
	self.position = position
	
	match type:
		
		DataHandler.PieceNames.black_pawn:
			self.InitPawn()




func InitPawn():
	self.pv = 5
	self.max_pv = 5
