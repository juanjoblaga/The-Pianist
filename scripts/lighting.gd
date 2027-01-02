extends RefCounted

# Small radial falloff textures shared by lamps, contact shadows and windows.
static func falloff() -> Texture2D:
    var img:=Image.create(96,96,false,Image.FORMAT_RGBA8)
    for y in 96:
        for x in 96:
            var a:=maxf(0,1.0-Vector2(x-47.5,y-47.5).length()/48.0)
            img.set_pixel(x,y,Color(1,1,1,a*a*(3-2*a)))
    return ImageTexture.create_from_image(img)

static func pool(canvas:CanvasItem,gradient:Texture2D,p:Vector2,size:Vector2,c:Color) -> void:
    canvas.draw_texture_rect(gradient,Rect2(p-size/2,size),false,c)

static func shade(canvas:CanvasItem,gradient:Texture2D,home:bool) -> void:
    if home:
        for r in [Rect2(53,222,98,36),Rect2(143,216,125,40),Rect2(206,268,168,67),Rect2(313,215,119,38),Rect2(409,209,211,57),Rect2(42,280,210,61),Rect2(455,56,123,33)]:
            canvas.draw_texture_rect(gradient,r,false,Color("#24132c85"))
        for x in [57,585]:
            pool(canvas,gradient,Vector2(x,223),Vector2(123,431),Color("#1a172550"))
    else:
        for x in [80,345,376]:
            pool(canvas,gradient,Vector2(x,219),Vector2(70,18),Color("#19182699"))
        pool(canvas,gradient,Vector2(209,215),Vector2(219,38),Color("#131829cc"))
        pool(canvas,gradient,Vector2(522,194),Vector2(229,52),Color("#16182699"))

static func light(canvas:CanvasItem,gradient:Texture2D,home:bool) -> void:
    canvas.draw_rect(Rect2(0,0,640,360),Color("#39132814") if home else Color("#14173738"))
    if home:
        pool(canvas,gradient,Vector2(249,152),Vector2(235,252),Color("#ffac4244"))
        pool(canvas,gradient,Vector2(244,111),Vector2(94,94),Color("#ffc55977"))
        pool(canvas,gradient,Vector2(244,111),Vector2(38,38),Color("#fff6c688"))
        pool(canvas,gradient,Vector2(302,231),Vector2(302,348),Color("#ffbd4f22"))
        pool(canvas,gradient,Vector2(551,115),Vector2(191,206),Color("#ffd78537"))
        pool(canvas,gradient,Vector2(481,296),Vector2(165,97),Color("#f9e8bc31"))
    else:
        pool(canvas,gradient,Vector2(374,238),Vector2(211,113),Color("#ffbc6039"))
        pool(canvas,gradient,Vector2(374,93),Vector2(132,132),Color("#ffc35455"))
        pool(canvas,gradient,Vector2(374,93),Vector2(45,45),Color("#fff7bbaa"))
        for x in [34,218,360,516,604]:
            pool(canvas,gradient,Vector2(x,48),Vector2(100,111),Color("#ffbc6429"))
    for x in [0,640]:
        for y in [0,360]:
            pool(canvas,gradient,Vector2(x,y),Vector2(430,370),Color("#100d2699"))
