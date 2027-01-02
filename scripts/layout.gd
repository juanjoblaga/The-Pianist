extends RefCounted
## Foot-space geometry in native pixels. Each footprint includes a small shoe margin.
const EXIT = Rect2(297,329,52,10)
const HOME = Rect2(95,54,452,282)
const STREET = Rect2(48,219,544,116)
const ROOM = {
    "west": Rect2(95,54,14,59),
    "east": Rect2(372,54,179,60),
    "planter": Rect2(109,54,36,19),
    "chair": Rect2(221,54,39,20),
    "table": Rect2(179,54,42,18),
    "beanbag": Rect2(316,54,56,20),
    "sill_west": Rect2(95,95,170,19),
    "sill_east": Rect2(314,95,233,19),
    "plants": Rect2(95,124,39,24),
    "bookcase": Rect2(95,173,33,49),
    "sofa": Rect2(138,142,143,32),
    "chaise": Rect2(138,165,62,39),
    "lamp": Rect2(110,157,24,17),
    "coffee": Rect2(201,188,62,27),
    "piano": Rect2(343,140,48,76),
    "partition": Rect2(383,110,22,108),
    "stool": Rect2(321,168,24,32),
    "bed": Rect2(417,141,94,88),
    "night": Rect2(506,134,41,26),
    "wardrobe": Rect2(508,160,39,83),
    "kitchen": Rect2(95,309,146,27),
    "fridge": Rect2(202,301,47,35),
    "clock": Rect2(255,313,28,23),
    "sink": Rect2(95,253,34,60),
    "dining": Rect2(176,243,98,36),
    "chairs_left": Rect2(183,225,32,68),
    "chairs_right": Rect2(232,225,32,68),
    "bathwall": Rect2(423,250,124,20),
    "jamb": Rect2(423,257,21,24),
    "lower_jamb": Rect2(423,320,21,16),
    "wc": Rect2(476,260,39,43),
    "basin": Rect2(439,258,41,43),
    "bath": Rect2(508,257,39,79)
}
const OUTSIDE = {
    "machine": Rect2(318,219,54,7),
    "bench": Rect2(158,219,114,6),
    "post": Rect2(54,219,37,5)
}
# Key, approach, reach, seated anchor, facing, contextual actions.
const SEATS = {
    "sofa": [Vector2(263,218),53,Vector2(227,177),0,["Lie down"]],
    "piano": [Vector2(324,221),48,Vector2(331,217),2,[]],
    "bed": [Vector2(462,239),51,Vector2(502,243),0,["Lie down","Sleep"]],
    "chair": [Vector2(246,80),39,Vector2(242,77),0,[]],
    "beanbag": [Vector2(339,80),40,Vector2(346,77),0,[]],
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

const EDGES = {
    "sofa":[Rect2(139,145,140,30),Rect2(143,174,55,30),Rect2(202,214,65,4)],
    "bed":[Rect2(408,142,99,89)],
    "piano":[Rect2(323,143,30,74)],
    "bench":[Rect2(160,218,108,10)],
    "chair":[Rect2(220,57,39,22)],
    "beanbag":[Rect2(316,55,54,24)]
}
const REACH={"sofa":49,"piano":46,"bed":49,"chair":55,"beanbag":54,"bench":62}
const HITBOX={
    "sofa":Rect2(138,116,146,91),"piano":Rect2(320,109,69,105),
    "bed":Rect2(406,113,102,122),"chair":Rect2(209,28,61,57),
    "beanbag":Rect2(306,27,73,58),"bench":Rect2(150,162,129,73)
}

static func clear_ray(p:Vector2,q:Vector2,id:String)->bool:
    for key in ["sill_west","sill_east","partition","bathwall","jamb","lower_jamb","dining","chairs_left","chairs_right","coffee","stool","sofa","chaise","bed","piano"]:
        if key==id or (key=="chaise" and id=="sofa") or (key=="stool" and id=="piano"):continue
        var bounds:Rect2=ROOM[key]
        var steps:=ceili(p.distance_to(q)/2.0)
        for i in range(1,steps):
            if bounds.has_point(p.lerp(q,float(i)/steps)):return false
    return true
