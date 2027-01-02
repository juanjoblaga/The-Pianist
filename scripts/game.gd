extends Node2D
## The Pianist: New Beginning / 0.4.1 visual preview.
## 640 × 360 world. Preview atlas and 36 × 48 master-based actor frames.
## Assets are constructed from one reusable palette/rig/prop library; no legacy game assets.

const VIEW = Vector2(640, 360)
const FRAME = Vector2(48, 64)
const FRAME_COUNT = 6
const MOVE_SPEED = 113.0
const INK = Color('#272831')
const CREAM = Color('#fff0d4')
const GOLD = Color('#e6b365')
const MIST = Color('#9fb4ba')
const SHADE = Color(0.10, 0.13, 0.18, 0.94)
var scene_id := 'room'
var player_position := Vector2(340, 283)
var player_direction := 0
var player_anim := 0.0
var player_walking := false
const Layout = preload("res://scripts/layout.gd")
enum Pose { FREE, SEATED, LYING, SLEEPING, PLAYING }
var pose := Pose.FREE
const LightPass = preload("res://scripts/lighting.gd")
var gradient := LightPass.falloff()
var debug_navigation := false
# Compatibility accessors for the existing M2 regression harness.
var player_seated: bool:
    get: return pose != Pose.FREE
    set(value): pose = Pose.SEATED if value else Pose.FREE
var play_piano: bool:
    get: return pose == Pose.PLAYING
    set(value):
        if value: pose = Pose.PLAYING
        elif pose == Pose.PLAYING: pose = Pose.FREE
var seat_type := ''
var seat_return_position := Vector2(340, 283)
var npc_position := Vector2(408, 282)
var npc_direction := 6
var npc_anim := 0.0
var npc_motion := 0.0
var npc_walking := false
var npc_seated := false
var started := false
var show_dialogue := false
var dialogue_speaker := ''
var dialogue_text := ''
var portrait_kind := 'happy'
var control_joystick_id := -1
var joystick_vec := Vector2.ZERO
var mouse_joystick := false
var transition_lock := 0.0
var sound_on := true
var click := preload("res://scripts/feedback.gd").new()
var pages: Array[String] = []
var show_help := false
var waiting_release := false
var toast := ''
var toast_seconds := 0.0
var dialogue_count := 0

func _ready() -> void:
    add_child(click)
    texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    set_process(true)
    set_process_input(true)
    queue_redraw()

func _move_vector() -> Vector2:
    var result := Vector2.ZERO
    if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A): result.x -= 1
    if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D): result.x += 1
    if Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W): result.y -= 1
    if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S): result.y += 1
    if joystick_vec.length() > 0.10: result = joystick_vec
    return result.normalized() if result.length() > 1.0 else result

func _dir_from_vector(v: Vector2) -> int:
    if v.length_squared() < 0.0001:
        return player_direction
    return posmod(roundi(atan2(v.x, v.y) / (PI / 4.0)), 8)

func _move_with_collision(displacement: Vector2) -> void:
    var steps := maxi(1, ceili(displacement.length() / 4.0))
    var step := displacement / float(steps)
    for i in range(steps):
        if _can_step(player_position + Vector2(step.x, 0)):
            player_position.x += step.x
        if _can_step(player_position + Vector2(0, step.y)):
            player_position.y += step.y

func _try_position(at: Vector2) -> bool:
    return Layout.valid(at,scene_id == "room") and (scene_id == "room" or at.distance_squared_to(npc_position) >= 27*27)

func _can_step(at: Vector2) -> bool:
    if _try_position(at): return true
    # A loaded or interrupted game may start in contact. Only allow separation.
    return scene_id == "courtyard" and player_position.distance_squared_to(npc_position) < 729 and at.distance_squared_to(npc_position) > player_position.distance_squared_to(npc_position) and Layout.valid(at,false)

func _process(delta: float) -> void:
    if not started: return
    transition_lock = maxf(0.0, transition_lock-delta)
    toast_seconds = maxf(0.0, toast_seconds-delta)
    if show_help or show_dialogue:
        npc_walking = false
        player_walking = false
        player_anim = 0.0
        queue_redraw()
        return
    var v := _move_vector()
    if waiting_release:
        if v.length() <= 0.14: waiting_release = false
        v = Vector2.ZERO
    player_walking = not player_seated and v.length() > 0.14
    if player_seated and v.length() > 0.23:
        _stand_up()
        player_walking = true
    if player_walking:
        player_direction = _dir_from_vector(v)

        var before := player_position
        _move_with_collision(v * minf(delta, 0.1) * MOVE_SPEED)
        var travel := player_position.distance_to(before)
        player_walking = travel > 0.001
        player_anim = fmod(player_anim + travel/12.5,6.0) if player_walking else 0.0
    else:
        player_anim = 0.0
    npc_motion += delta
    if not npc_seated:
        var center_x := 407.0 if scene_id == 'room' else 403.0
        var amplitude := 15.0 if scene_id == 'room' else 22.0
        var target_x := center_x + sin(npc_motion*0.43)*amplitude
        var diff := target_x - npc_position.x
        var next := npc_position + Vector2(clampf(diff,-17.0*delta,17.0*delta),0)
        var keep_clear := seat_return_position if player_seated else player_position
        var distance := next.distance_to(keep_clear)
        npc_walking = absf(diff)>0.05 and (distance >= 28 or distance > npc_position.distance_to(keep_clear))
        if npc_walking: npc_position = next
        if npc_walking:
            npc_direction = 2 if diff>0 else 6
            npc_anim += minf(absf(diff),17.0*delta)/3.2
        else:
            npc_direction = 6
            npc_anim = 0.0
    if transition_lock <= 0.0 and not player_seated and Layout.EXIT.has_point(player_position):
        if v.y > 0.1: _switch_location()
    queue_redraw()

func _reset_touch_input() -> void:
    control_joystick_id = -1
    mouse_joystick = false
    joystick_vec = Vector2.ZERO

func _cancel() -> void:
    _reset_touch_input()
    if show_dialogue:
        pages.clear()
        show_dialogue=false
    elif show_help: show_help=false
    elif player_seated: _stand_up()
    elif started: show_help=true

func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_GO_BACK_REQUEST:
        _cancel()
        queue_redraw()
    if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
        _reset_touch_input()
        player_walking = false

func _stand_up() -> void:
    # Seating teleports the actor onto furniture, often inside a blocked rectangle.
    # Return to the exact walkable point where SIT/PLAY was triggered.
    player_seated = false
    play_piano = false
    seat_type = ''
    if _try_position(seat_return_position):
        player_position = seat_return_position
    else:
        # Defensive fallback for changed collision layouts or saved state.
        var safe_spot := Vector2(332, 310) if scene_id == 'room' else Vector2(219, 232)
        if _try_position(safe_spot):
            player_position = safe_spot
        else:
            # Search the walkable floor if an NPC blocks the fallback.
            for y in range(225, 331, 8):
                for x in range(80, 570, 8):
                    var candidate := Vector2(x, y)
                    if _try_position(candidate):
                        player_position = candidate
                        return

func _switch_location() -> void:
    scene_id = 'courtyard' if scene_id == 'room' else 'room'
    player_position = Vector2(332, 310) if scene_id == 'room' else Vector2(321, 290)
    seat_return_position = player_position
    player_direction = 4
    player_seated = false
    seat_type = ''
    play_piano = false
    player_walking = false
    _reset_touch_input()
    npc_position = Vector2(402, 280) if scene_id=='room' else Vector2(400, 278)
    npc_direction = 6
    transition_lock = 1.0
    waiting_release = _move_vector().length()>0.14
    show_help = false
    show_dialogue = false
    pages.clear()
    toast = 'NEW ISLINGTON' if scene_id=='courtyard' else 'THE APARTMENT'
    toast_seconds = 0

func _target() -> String:
    if player_seated: return seat_type
    var candidates: Array = []
    if scene_id!="room" or player_position.x<426 or player_position.y<250:
        candidates.append(["belen", npc_position, 55.0])
    for id in Layout.seats(scene_id=="room"):
        var spec: Array = Layout.SEATS[id]
        if scene_id == "room" and (id in ["chair","beanbag"]) != (player_position.y < 102): continue
        if id=="bed" and player_position.y>=250 and player_position.x>=426: continue
        candidates.append([id,spec[0],spec[1]])
    if scene_id=="room" and player_position.y>=170 and player_position.y<253:
        candidates.append(["sofa",Vector2(173,209),39])
        candidates.append(["piano",Vector2(316,177),39])
        candidates.append(["bed",Vector2(538,241),42])
    if scene_id=="room" and player_position.y>=135 and player_position.y<=215:
        candidates.append(["sofa",Vector2(276,168),25])
    var best := ""
    var best_distance := INF
    for candidate in candidates:
        var distance := player_position.distance_to(candidate[1])
        var facing := Vector2.DOWN.rotated(-player_direction*PI/4)
        var score := distance - 5*facing.dot(player_position.direction_to(candidate[1]))
        if distance < candidate[2] and score < best_distance:
            best = candidate[0]
            best_distance = score
    return best

func _say(message: String) -> void:
    pages.clear()
    var lines:=PackedStringArray()
    var font:=ThemeDB.fallback_font
    for paragraph in message.split("\n"):
        var line:=""
        for word in paragraph.split(" ",false):
            var candidate:=word if line=="" else line+" "+word
            if line!="" and font.get_string_size(candidate,0,-1,16).x>422:
                lines.append(line)
                line=""
            if line!="": line+=" "
            for letter in word:
                if font.get_string_size(line+letter,0,-1,16).x>422:
                    lines.append(line)
                    line=""
                line+=letter
        lines.append(line)
    for i in range(0,lines.size(),3):
        pages.append("\n".join(lines.slice(i,mini(i+3,lines.size()))))
    dialogue_text=pages.pop_front() if not pages.is_empty() else ""
    show_dialogue=true
    _reset_touch_input()

func _act() -> void:
    if sound_on and click.is_inside_tree() and not click.playing and AudioServer.get_driver_name()!="Dummy": click.play()
    if not started:
        started = true
        return
    if show_help:
        show_help = false
        return
    if show_dialogue:
        if pages.is_empty(): show_dialogue = false
        else: dialogue_text=pages.pop_front()
        return
    if player_seated:
        _stand_up()
        return
    var target := _target()
    if target != '':
        toast_seconds = 0
        _reset_touch_input()
        player_walking = false
    match target:
        'belen':
            dialogue_speaker = 'BELÉN'
            dialogue_count += 1
            if scene_id=='room':
                dialogue_text = 'Now this actually feels like a home.\nI call the comfortable chair.'
                portrait_kind = 'happy'
            else:
                dialogue_text = 'You came all this way?\nKeep me company for a minute.'
                portrait_kind = 'smoking'
            _say(dialogue_text)
        'sofa','bed','bench','chair','beanbag','piano':
            var spec: Array = Layout.SEATS[target]
            seat_return_position = player_position
            seat_type = target
            pose = Pose.PLAYING if target=="piano" else Pose.SEATED
            player_position = spec[2]
            player_direction = spec[3]
            waiting_release = _move_vector().length()>0.14
            if play_piano:
                dialogue_speaker = 'THE PIANIST'
                dialogue_text = 'One phrase. Just one more.\nMaybe this time it will sing.'
                portrait_kind = 'thoughtful'
                _say(dialogue_text)
        _:
            toast = 'Move closer to something.'
            toast_seconds = 1.4

func _secondary() -> String:
    if not player_seated: return ""
    var actions: Array = Layout.SEATS[seat_type][4]
    var index := int(pose)-int(Pose.SEATED)
    return actions[index] if index>=0 and index<actions.size() else ""

func _rest() -> void:
    if show_help or show_dialogue or _secondary()=="": return
    pose = Pose.LYING if pose==Pose.SEATED else Pose.SLEEPING
    _reset_touch_input()

func _press_at(pos: Vector2) -> void:
    if not started:
        started = true
        return
    if show_help or show_dialogue:
        _act()
        return
    if pos.distance_to(Vector2(580,288))<49:
        _act()
    elif pos.distance_to(Vector2(481,289))<42: _rest()
    elif pos.distance_to(Vector2(532,28))<24: evening = not evening
    elif pos.x>553 and pos.y<59:
        _reset_touch_input()
        show_help = true
    elif pos.x<82 and pos.y<58:
        sound_on = not sound_on

func _input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        match event.keycode:
            KEY_ENTER, KEY_SPACE, KEY_E: _act()
            KEY_F3: debug_navigation = not debug_navigation
            KEY_R: _rest()
            KEY_ESCAPE: _cancel()
            KEY_M: sound_on = not sound_on
        queue_redraw()
    elif event is InputEventScreenTouch:
        var p = event.position
        if event.pressed:
            if p.x<150 and p.y>229 and started and not show_dialogue and not show_help:
                if control_joystick_id != -1 or mouse_joystick: return
                control_joystick_id = event.index
                joystick_vec = (p-Vector2(70, 289)).limit_length(48)/48.0
            else: _press_at(p)
        elif event.index == control_joystick_id:
            control_joystick_id = -1
            joystick_vec = Vector2.ZERO
        queue_redraw()
    elif event is InputEventScreenDrag and event.index == control_joystick_id:
        joystick_vec = (event.position-Vector2(70,289)).limit_length(48)/48.0
        queue_redraw()
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.device == InputEvent.DEVICE_ID_EMULATION or control_joystick_id != -1: return
        if event.pressed:
            if event.position.x < 150 and event.position.y>229 and started and not show_dialogue and not show_help:
                mouse_joystick = true
                joystick_vec = (event.position-Vector2(70,289)).limit_length(48)/48.0
            else: _press_at(event.position)
        else:
            mouse_joystick = false
            joystick_vec = Vector2.ZERO
        queue_redraw()
    elif event is InputEventMouseMotion and mouse_joystick:
        joystick_vec = (event.position-Vector2(70,289)).limit_length(48)/48.0

func _rect(r: Rect2,c: Color) -> void:
    draw_rect(r,c,true)

func _text(s:String,x:float,y:float,size:int=16,tint:Color=CREAM) -> void:
    draw_string(ThemeDB.fallback_font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,tint)

func _render_hud() -> void:
    for pt in [Vector2(36,28),Vector2(532,28),Vector2(593,28)]:
        draw_circle(pt,16,Color("#151420c8"))
        draw_arc(pt,16,0,TAU,32,Color("#cba977ad"),1)
    _text("♪" if sound_on else "×",30,34,17,GOLD)
    _text("☼" if evening else "☽",525,34,16,CREAM)
    _text("?",589,34,16,CREAM)

func _render_controls() -> void:
    var stick := Vector2(70,289)
    var action := Vector2(580,288)
    var name_tag := "Stand" if player_seated else str({"belen":"Talk","piano":"Play","":"Act"}.get(_target(),"Sit"))
    draw_circle(stick,34,Color("#19182641"))
    draw_arc(stick,34,0,TAU,64,Color("#ffefd889"),1)
    draw_circle((stick+joystick_vec*24).round(),15,Color("#ffffee70"))
    draw_circle(action,30,Color("#18172599"))
    draw_arc(action,30,0,TAU,64,GOLD,1)
    _text(name_tag,action.x-ThemeDB.fallback_font.get_string_size(name_tag,0,-1,15).x/2,294,15)
    var extra := _secondary()
    if extra!="":
        _rect(Rect2(439,270,84,38),SHADE)
        draw_rect(Rect2(439,270,84,38),GOLD,false)
        _text(extra,481-ThemeDB.fallback_font.get_string_size(extra,0,-1,15).x/2,294,15,GOLD)

func _render_dialogue() -> void:
    var y := 13 if player_position.y > 208 else 216
    _rect(Rect2(23,y,594,128),Color("#171925fa"))
    draw_rect(Rect2(27,y+4,586,120),Color("#b18958"),false)
    for x in [27,613]:
        for dy in [4,124]:
            draw_circle(Vector2(x,y+dy),2,GOLD)
    draw_texture_rect_region(PORTRAITS,Rect2(34,y+10,108,108),Rect2(108 if dialogue_speaker=="BELÉN" else 0,0,108,108))
    _rect(Rect2(148,y+15,1,98),Color("#876447"))
    _text(dialogue_speaker,164,y+31,16,GOLD)
    draw_multiline_string(ThemeDB.fallback_font,Vector2(164,y+56),dialogue_text,HORIZONTAL_ALIGNMENT_LEFT,429,16,3,CREAM)
    _text("Continue   ›",511,y+116,13,GOLD)

func _overlay() -> void:
    var home := scene_id=="room"
    draw_rect(Layout.HOME if home else Layout.STREET,Color("#3fff8738"))
    var shapes := Layout.ROOM if home else Layout.OUTSIDE
    for key in shapes:
        draw_rect(shapes[key],Color("#f233448a"))
    for id in Layout.seats(home):
        var spec: Array=Layout.SEATS[id]
        draw_arc(spec[0],spec[1],0,TAU,48,Color.YELLOW,1)
    draw_circle(npc_position,27,Color("#ff345548"))
    draw_arc(npc_position,55,0,TAU,48,Color.YELLOW,1)
    draw_rect(Layout.EXIT,Color.CYAN)
    draw_circle(player_position,3,Color.WHITE)

const ATLAS=preload("res://visual/objects.png")
const CITY=preload("res://visual/facade.png")
const CELLS=preload("res://visual/regions.gd").DATA
const HERO=preload("res://visual/c01.png")
const PORTRAITS=preload("res://visual/faces.png")
var evening:=true
var layers:Array=[]

func prop(id:String,x:float,y:float) -> void:
    var r:Array=CELLS[id]
    draw_texture_rect_region(ATLAS,Rect2(x,y,r[2],r[3]),Rect2(r[0],r[1],r[2],r[3]))

func cover(id:String,x:int,y:int,w:int,h:int) -> void:
    var r:Array=CELLS[id]
    for j in range(0,h,r[3]):
        for i in range(0,w,r[2]):
            var size:=Vector2(mini(r[2],w-i),mini(r[3],h-j))
            draw_texture_rect_region(ATLAS,Rect2(Vector2(x+i,y+j),size),Rect2(Vector2(r[0],r[1]),size))

func bar(x:int,y:int,w:int,h:int,c:String) -> void:
    draw_rect(Rect2(x,y,w,h),Color(c))

func wall(x:int,y:int,w:int,h:int) -> void:
    bar(x-2,y-2,w+4,h+5,"231d29")
    bar(x,y,w,h,"533634")
    bar(x+1,y+1,w-2,h-2,"815747")
    bar(x+2,y+2,w-4,h-4,"bb8762")
    bar(x+2,y+2,w-4,1,"f1c994")
    bar(x+2,y+h-3,w-4,1,"905342")

func glass(x:int,y:int,w:int) -> void:
    bar(x-2,y-2,w+4,20,"38292b")
    bar(x,y,w,16,"b9dbe48b")
    bar(x,y,w,2,"e2c99e")
    bar(x,y+14,w,2,"d8bc95")
    for j in range(x,x+w,31):
        bar(j,y,2,16,"735545")
        bar(j+2,y,1,16,"fff2d6")
        draw_line(Vector2(j+5,y+13),Vector2(j+14,y+3),Color("ffffff60"),2)
    bar(x,y+17,w,2,"36263388")

func place(id:String,x:int,y:int,z:int=0) -> void:
    var r:Array=CELLS[id]
    var foot:int=y+r[3]
    LightPass.pool(self,gradient,Vector2(x+r[2]*0.5+3,foot-3),Vector2(r[2]*1.45,r[3]*0.47),Color("#23172ccb"))
    layers.append([z if z else foot-2,id,x,y])

func skyline() -> void:
    for x in [-264,216]:
        for y in [-77,243]:
            draw_texture(CITY,Vector2(x,y))
    bar(0,0,640,360,"201f3940" if evening else "9dbade57")
    for x in [6,55,382,580]:
        prop("ivy",x,-10)
    for x in [-2,565]:
        for y in [101,225]:
            prop("iron",x,y)
            prop("ivy",x+7,y+24)

func _interior() -> void:
    skyline()
    bar(71,97,503,262,"181623cb")
    bar(95,49,288,65,"25212d")
    cover("deck",101,51,277,59)
    for i in range(102,378,8):
        bar(i,36,2,17,"30262b")
        bar(i,37,1,15,"b28a64")
    bar(100,33,280,4,"29212a")
    bar(100,33,280,1,"eac894")
    wall(94,35,8,74)
    wall(377,35,8,74)
    cover("oak",89,108,464,232)
    cover("tile",435,260,118,78)
    prop("runner",408,118)
    prop("rug",137,129)
    wall(79,98,10,250)
    wall(553,98,10,250)
    wall(80,98,43,12)
    wall(373,98,189,12)
    wall(388,105,11,112)
    wall(80,338,217,10)
    wall(349,338,212,10)
    wall(430,251,124,10)
    wall(430,256,8,24)
    wall(430,319,8,20)
    bar(297,333,52,22,"423034")
    cover("deck",298,332,50,21)
    bar(298,333,50,2,"f1cb84")
    bar(121,100,253,2,"e6c497")
    glass(122,89,139)
    glass(317,89,58)
    glass(418,92,99)
    prop("curtains",412,78)
    prop("curtains",449,78)
    prop("curtains",486,78)
    prop("landscape",382,93)
    bar(91,110,457,5,"48212d45")
    bar(91,110,6,225,"30132735")
    place("ficus",108,21)
    place("bistro",185,35)
    place("chair",226,35)
    place("bag",321,39)
    place("ficus",96,97)
    place("books",91,151)
    place("pot",98,198)
    place("sectional",143,121,174)
    place("lamp",114,114)
    place("coffee",207,178)
    place("piano",348,115,214)
    place("stool",326,160,197)
    bar(379,148,3,39,"382332")
    prop("pot",367,95)
    place("bed",413,116)
    place("night",510,113)
    place("armoire",517,157)
    place("ficus",509,198)
    place("dining",181,220)
    place("sink",90,236)
    place("counter",91,301)
    place("fridge",207,290)
    prop("volumes",115,191)
    place("clock",260,285,335)
    place("vanity",445,247)
    place("toilet",483,262)
    place("bath",517,262)
    bar(514,262,2,67,"efe5d7")
    bar(516,262,8,67,"abddf640")
    bar(466,315,38,16,"453949")
    for j in range(317,330,3): bar(468,j,34,1,"726374")
    if not evening:
        for x in [124,197,320,418,467]:
            var w:=43 if x!=320 else 34
            draw_colored_polygon(PackedVector2Array([Vector2(x,111),Vector2(x+w,111),Vector2(x+w+26,205),Vector2(x+26,205)]),Color("fff3ac21"))

func _street() -> void:
    skyline()
    cover("paving",0,135,640,225)
    for y in [140,156,312,328]:
        bar(0,y,640,6,"272533")
        bar(0,y+1,640,1,"baaf9b")
    for x in range(0,640,8): bar(x,297,5,3,"ebbc65")
    bar(0,302,640,2,"fff0bf")
    var time:=fmod(npc_motion,23.0)
    var offset:=0.0
    if time>9 and time<16: offset=-650*pow((time-9)/7.0,2)
    elif time>=16: offset=251*pow((23-time)/7.0,2)
    bar(0,83,640,1,"211f2e")
    bar(0,86,640,1,"44394a")
    prop("tram",401+roundi(offset),94)
    prop("tree",-19,62)
    prop("tree",230,42)
    prop("tree",568,73)
    place("flowers",394,173)
    place("flowers",487,173)
    prop("pot",378,187)
    for x in [24,277,612]:
        LightPass.pool(self,gradient,Vector2(x,165),Vector2(75,24),Color("18112488"))
    place("light",58,115)
    place("light",564,114)
    prop("shelter",119,120)
    bar(132,131,150,18,"282b38")
    _text("NEW ISLINGTON",156,145,12,GOLD)
    place("bench",164,172)
    place("machine",327,153)
    for x in [0,82,164,434,516,598]:
        prop("iron",x,328)
    cover("deck",297,335,52,25)
    for x in [293,351]: bar(x,332,3,28,"ebc479")


func _player() -> void:
    var p:=player_position.round()
    if not player_seated:
        var col:=int(player_anim)%6+1 if player_walking else 0
        draw_texture_rect_region(HERO,Rect2(p-Vector2(18,46),Vector2(36,48)),Rect2(col*36,player_direction*48,36,48))
        return
    match seat_type:
        "sofa":
            if pose==Pose.LYING: prop("recline",180,138)
            else: prop("sit",219,138)
        "bed":
            if pose==Pose.SEATED: prop("sit",451,203)
            else:
                prop("sleep" if pose==Pose.SLEEPING else "awake",448,135)
                var r:Array=CELLS.bed
                var dy:=40 if pose==Pose.SLEEPING else 50
                draw_texture_rect_region(ATLAS,Rect2(431,116+dy,57,24),Rect2(r[0]+18,r[1]+dy,57,24))
        "piano":
            prop("keys",326,151)
            var shift:=roundi(sin(npc_motion*6.0)*2)
            bar(348,165+shift,4,2,"efb88e")
            bar(348,168-shift,4,2,"f9c291")
        "chair": prop("chairpose",227,37)
        "beanbag": prop("relax",334,37)
        "bench": prop("sit",210,184)

func _draw() -> void:
    layers.clear()
    if scene_id=="room": _interior()
    else: _street()
    if not player_seated: LightPass.pool(self,gradient,player_position.round(),Vector2(31,9),Color("#190f20bf"))
    LightPass.pool(self,gradient,npc_position.round(),Vector2(29,9),Color("#190f20bb"))
    layers.append([player_position.y,"hero",0,0])
    layers.append([npc_position.y,"visitor",0,0])
    layers.sort_custom(func(a,b):return a[0]<b[0])
    for item in layers:
        match item[1]:
            "hero": _player()
            "visitor":
                var side:="west" if npc_direction==6 else "side"
                if show_dialogue and not play_piano:
                    prop("front",roundi(npc_position.x)-8,roundi(npc_position.y)-44)
                elif npc_walking:
                    prop(side+str(int(npc_anim)%6),roundi(npc_position.x)-13,roundi(npc_position.y)-45)
                else:
                    prop(side,roundi(npc_position.x)-8,roundi(npc_position.y)-44)
            _: prop(item[1],item[2],item[3])
    if scene_id=="room":
        if player_position.y<108 and player_position.x<262: glass(122,89,139)
        if player_position.y<108 and player_position.x>317: glass(317,89,58)
        if evening:
            bar(0,0,640,360,"290e2815")
            for pt in [Vector2(142,131),Vector2(524,123)]:
                LightPass.pool(self,gradient,pt,Vector2(167,158),Color("ffb7474a"))
                LightPass.pool(self,gradient,pt,Vector2(50,49),Color("ffe38b70"))
    elif evening:
        bar(0,0,640,360,"1e214035")
        for i in [72,578]:
            LightPass.pool(self,gradient,Vector2(i,132),Vector2(90,90),Color("ffc24a66"))
            LightPass.pool(self,gradient,Vector2(i,224),Vector2(175,75),Color("ffce8844"))
    if scene_id=="room":
        for pos in [Vector2(95,308),Vector2(393,112),Vector2(553,117),Vector2(435,265)]:
            LightPass.pool(self,gradient,pos,Vector2(128,108),Color("32172f52"))
    for x in [0,640]: LightPass.pool(self,gradient,Vector2(x,180),Vector2(174,685),Color("0d0e259e"))
    if debug_navigation: _overlay()
    if started and not show_dialogue and not show_help and not debug_navigation: _render_hud()
    if not started:
        _rect(Rect2(179,304,282,46),Color("151420ed"))
        draw_rect(Rect2(182,307,276,40),Color("bf995f"),false)
        _text("THE PIANIST",199,332,16,GOLD)
        _text("Tap to begin   ›",329,332,15,CREAM)
        return
    if not show_dialogue and not show_help and not debug_navigation: _render_controls()
    if toast_seconds>0.0 and not show_dialogue and not show_help and player_position.y>140:
        _rect(Rect2(207,53,235,31),SHADE)
        _text(toast,217,76,15,CREAM)
    if show_dialogue:
        _render_dialogue()
    if show_help:
        _rect(Rect2(81,58,480,250),Color('#222733f6'))
        draw_rect(Rect2(81,58,480,250),GOLD,false,2)
        _text('HOW TO PLAY',111,96,23,GOLD)
        _text('Move: touch joystick or WASD / arrow keys',111,130,17,CREAM)
        _text('Interact: ACT, E, Space or Enter',111,159,17,CREAM)
        _text('Walk south through the doorway to switch areas.',111,189,16,CREAM)
        _text('Sofa or bed: tap Lie down or press R. R again to sleep.',111,219,16,CREAM)
        _text('Balcony north · Bathroom east · Tap to close.',111,248,16,CREAM)
