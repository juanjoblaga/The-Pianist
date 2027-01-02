extends RefCounted
## Foot-space geometry in native pixels. Each footprint includes a small shoe margin.
const EXIT = Rect2(297,329,52,10)
const HOME = Rect2(68,54,508,282)
const STREET = Rect2(48,219,544,116)
const ROOM = {
    "rail": Rect2(68,54,508,5),
    "planter": Rect2(68,54,89,23),
    "chair": Rect2(274,54,35,23),
    "table": Rect2(309,54,36,23),
    "beanbag": Rect2(474,54,83,23),
    "sill_west": Rect2(68,85,200,21),
    "sill_east": Rect2(332,85,244,21),
    "plants": Rect2(108,121,39,19),
    "bookcase": Rect2(68,173,54,68),
    "sofa": Rect2(103,164,159,55),
    "lamp": Rect2(231,143,23,25),
    "coffee": Rect2(161,208,80,30),
    "piano": Rect2(340,158,84,66),
    "stool": Rect2(320,225,54,10),
    "bed": Rect2(436,152,140,88),
    "kitchen": Rect2(68,274,156,39),
    "dining": Rect2(233,259,94,38),
    "chairs_left": Rect2(244,239,26,72),
    "chairs_right": Rect2(300,239,26,72),
    "partition": Rect2(433,243,143,10),
    "jamb": Rect2(433,253,10,26),
    "lower_jamb": Rect2(433,317,10,19),
    "wc": Rect2(443,253,35,43),
    "basin": Rect2(478,253,47,30),
    "bath": Rect2(525,253,51,60),
    "skirting": Rect2(443,319,133,17)
}
const OUTSIDE = {
    "machine": Rect2(318,219,54,7),
    "bench": Rect2(136,219,142,5),
    "post": Rect2(54,219,37,5)
}
# Key, approach, reach, seated anchor, facing, contextual actions.
const SEATS = {
    "sofa": [Vector2(263,218),53,Vector2(196,206),0,["Lie down"]],
    "piano": [Vector2(324,221),48,Vector2(346,230),4,[]],
    "bed": [Vector2(462,239),51,Vector2(502,243),0,["Lie down","Sleep"]],
    "chair": [Vector2(290,78),24,Vector2(290,78),0,[]],
    "beanbag": [Vector2(513,78),28,Vector2(513,77),0,[]],
    "bench": [Vector2(219,232),57,Vector2(220,221),0,[]]
}
static func seats(room: bool) -> Array:
    return ["sofa","bed","piano","chair","beanbag"] if room else ["bench"]

static func valid(p: Vector2, room: bool) -> bool:
    if not (HOME if room else STREET).has_point(p): return false
    var shapes := ROOM if room else OUTSIDE
    for key in shapes:
        if shapes[key].has_point(p): return false
    return true
