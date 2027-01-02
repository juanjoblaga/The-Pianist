extends "res://scripts/game.gd"
# Editor/CI only, never imported by the game. Explicit file loads under .gdignore.
var sofa := ImageTexture.create_from_image(Image.load_from_file("res://tests/review/F01-v1.png"))
var actor := ImageTexture.create_from_image(Image.load_from_file("res://tests/review/C01.png"))

func _floor():
    super()
    _rect(Rect2(106,144,153,80),Color("#8b6558"))
    draw_texture(sofa,Vector2(105,139))
    var table:=Rect2(168,202,67,34)
    draw_texture_rect_region(BG_ROOM,table,table)

func _player():
    draw_texture_rect_region(actor,Rect2(player_position-Vector2(24,62),Vector2(48,64)),Rect2(0,0,48,64))

func _draw():
    super()
    _rect(Rect2(150,10,340,23),SHADE)
    _text("REVIEW ONLY    ·    F01 v1    /    C01 standing",167,26,13,GOLD)
