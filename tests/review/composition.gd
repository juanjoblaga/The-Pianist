extends "res://scripts/game.gd"
# Editor/CI only, never imported by the game. Explicit file loads under .gdignore.
var sofa := ImageTexture.create_from_image(Image.load_from_file("res://tests/review/F01-v1.png"))
var instrument := ImageTexture.create_from_image(Image.load_from_file("res://tests/review/F02-v1.png"))
var quilt := ImageTexture.create_from_image(Image.load_from_file("res://tests/review/F03-v1.png"))
var actor := ImageTexture.create_from_image(Image.load_from_file("res://tests/review/C01.png"))

func _floor():
    super()
    _rect(Rect2(106,144,153,80),Color("#8b6558"))
    draw_texture(sofa,Vector2(105,139))
    for y in range(120,220,10):
        for x in [347,382]:
            draw_texture_rect_region(BG_ROOM,Rect2(x,y,36,10),Rect2(270,196,36,10))
    draw_texture(instrument,Vector2(330,125))
    draw_texture_rect_region(BG_ROOM,Rect2(361,216,42,15),Rect2(325,216,42,15))
    for y in range(126,241,13):
        for x in [434,505]:
            draw_texture_rect_region(BG_ROOM,Rect2(x,y,71,13),Rect2(267,192,71,13))
    draw_texture(quilt,Vector2(437,122))
    var table:=Rect2(168,202,67,34)
    draw_texture_rect_region(BG_ROOM,table,table)

func _player():
    draw_texture_rect_region(actor,Rect2(player_position-Vector2(24,62),Vector2(48,64)),Rect2(0,0,48,64))

func _draw():
    super()
    _rect(Rect2(150,10,340,23),SHADE)
    _text("REVIEW    ·    F01  F02  F03    /    C01 standing",167,26,13,GOLD)
