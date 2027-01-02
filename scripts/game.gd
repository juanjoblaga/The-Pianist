extends Node2D
## The Pianist: New Beginning / 0.3.2 development candidate.
## Original Godot implementation, unified 32px tiles, 48x64 actors, 192px portraits.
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
const BG_ROOM = preload('res://assets/room.png')
const BG_COURT = preload('res://assets/courtyard.png')
const PIANIST_WALK = preload('res://assets/pianist_walk.png')
const PIANIST_IDLE = preload('res://assets/pianist_idle.png')
const PIANIST_SIT = preload('res://assets/pianist_sit.png')
const BELEN_WALK = preload('res://assets/belen_walk.png')
const BELEN_IDLE = preload('res://assets/belen_idle.png')
const BELEN_SIT = preload('res://assets/belen_sit.png')
const FACE_PLAYER = preload('res://assets/pianist_thoughtful.png')
const FACE_VISITOR = preload('res://assets/belen_happy.png')
const FACE_VISITOR_SMOKING = preload('res://assets/belen_smoking.png')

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
            npc_anim += delta*8.0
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
    toast_seconds = 2.4

func _target() -> String:
    if player_seated: return seat_type
    var candidates: Array = []
    if scene_id!="room" or player_position.x<433 or player_position.y<250:
        candidates.append(["belen", npc_position, 55.0])
    for id in Layout.seats(scene_id=="room"):
        var spec: Array = Layout.SEATS[id]
        if scene_id == "room" and (id in ["chair","beanbag"]) != (player_position.y < 92): continue
        if id=="bed" and player_position.y>=253 and player_position.x>=433: continue
        candidates.append([id,spec[0],spec[1]])
    if scene_id=="room" and player_position.y>=219 and player_position.y<253:
        candidates.append(["sofa",Vector2(141,222),36])
        candidates.append(["piano",Vector2(384,229),33])
        candidates.append(["bed",Vector2(538,241),42])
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
    elif pos.x>543 and pos.y<59:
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

func _draw_actor(sprite:Texture2D, idle:Texture2D, seated:Texture2D, pos:Vector2, dir:int, anim:float, sitting:bool, walking:bool) -> void:
    var xx := roundf(pos.x)-24.0
    var yy := roundf(pos.y)-62.0
    if sitting:
        draw_texture_rect(seated,Rect2(xx,yy,48,64),false)
    elif walking:
        var idx := int(anim)%FRAME_COUNT
        draw_texture_rect_region(sprite,Rect2(xx,yy,48,64),Rect2(idx*48,dir*64,48,64))
    else:
        draw_texture_rect_region(idle,Rect2(xx,yy,48,64),Rect2(0,dir*64,48,64))

func _render_hud() -> void:
    _rect(Rect2(12,10,64,25),SHADE)
    _text("Sound" if sound_on else "Muted",21,27,13,GOLD)
    _rect(Rect2(560,10,66,25),SHADE)
    _text("Help  ?",570,27,13,GOLD)

func _render_controls() -> void:
    var stick := Vector2(70,289)
    var action := Vector2(580,288)
    var name_tag := "Stand" if player_seated else str({"belen":"Talk","piano":"Play","":"Act"}.get(_target(),"Sit"))
    draw_circle(stick,41,Color("#19182641"))
    draw_arc(stick,41,0,TAU,64,Color("#ffefd889"),1)
    draw_circle((stick+joystick_vec*24).round(),15,Color("#ffffee70"))
    draw_circle(action,34,Color("#18172588"))
    draw_arc(action,34,0,TAU,64,GOLD,1)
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
    var face := FACE_PLAYER
    if dialogue_speaker=="BELÉN":
        face = FACE_VISITOR_SMOKING if portrait_kind=="smoking" else FACE_VISITOR
    draw_texture_rect(face,Rect2(34,y+10,108,108),false)
    _rect(Rect2(148,y+15,1,98),Color("#876447"))
    _text(dialogue_speaker,164,y+31,16,GOLD)
    draw_multiline_string(ThemeDB.fallback_font,Vector2(164,y+56),dialogue_text,HORIZONTAL_ALIGNMENT_LEFT,429,16,3,CREAM)
    _text("Continue   ›",511,y+114,13,GOLD)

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

func _floor() -> void:
    if scene_id!="room":
        draw_texture(BG_COURT,Vector2.ZERO)
        _rect(Rect2(116,113,187,12),Color("#282733"))
        _text("NEW ISLINGTON",162,123,10,GOLD)
        _rect(Rect2(137,141,111,1),GOLD)
        _text("Trams to",191,155,11,CREAM)
        _text("Piccadilly",191,170,13,CREAM)
        return
    draw_texture(BG_ROOM,Vector2.ZERO)
    # Repeat a clean section of the existing floor, skipping the piano stool.
    for y in [76,91]:
        draw_texture_rect_region(BG_ROOM,Rect2(265,y,70,15),Rect2(268,195,70,15))
    _rect(Rect2(265,89,70,3),Color("#684133"))
    _rect(Rect2(265,89,70,1),Color("#f6c786"))
    for x in [262,335]:
        _rect(Rect2(x,79,4,27),Color("#433134"))
        _rect(Rect2(x,79,1,26),Color("#cb985c"))
    # Clear the left jamb between the WC and the door. Reuse the current tile.
    for x in range(433,478,8):
        draw_texture_rect_region(BG_ROOM,Rect2(x,298,8,19),Rect2(484,292,8,19))
    _rect(Rect2(433,279,7,38),Color("#ad9077"))
    _rect(Rect2(433,279,2,38),Color("#e4c195"))

func _player() -> void:
    if pose==Pose.LYING or pose==Pose.SLEEPING:
        # Temporary blocking with existing M2 sprite until authored poses are approved.
        var on_bed := seat_type=="bed"
        draw_set_transform(Vector2(507,161) if on_bed else Vector2(151,184),0 if on_bed else -PI/2)
        draw_texture_rect_region(PIANIST_IDLE,Rect2(-24,0,48,64),Rect2(0,0,48,64))
        draw_set_transform(Vector2.ZERO)
        if pose==Pose.SLEEPING:
            draw_texture_rect_region(BG_ROOM,Rect2(478,194,61,34),Rect2(478,194,61,34))
    elif play_piano:
        _draw_actor(PIANIST_WALK,PIANIST_IDLE,PIANIST_SIT,Vector2(370,228),4,0,false,false)
        draw_texture_rect_region(BG_ROOM,Rect2(325,216,42,15),Rect2(325,216,42,15))
    else:
        _draw_actor(PIANIST_WALK,PIANIST_IDLE,PIANIST_SIT,player_position,player_direction,player_anim,player_seated,player_walking)
    if scene_id=="room":
        if player_position.y<91 and (player_position.x<265 or player_position.x>335):
            var rail:=Rect2(48,77,217,15) if player_position.x<265 else Rect2(335,77,259,15)
            draw_texture_rect_region(BG_ROOM,rail,rail)
        for cut in [Rect2(168,203,67,33),Rect2(239,247,85,47),Rect2(72,265,146,42),Rect2(435,126,141,111),Rect2(347,120,71,99),Rect2(107,145,151,55),Rect2(72,163,36,78)]:
            if player_position.y<cut.end.y and absf(player_position.x-cut.get_center().x)<cut.size.x/2+24:
                draw_texture_rect_region(BG_ROOM,cut,cut)

func _draw() -> void:
    _floor()
    LightPass.shade(self,gradient,scene_id=="room")
    for foot in [npc_position,player_position]:
        if foot==player_position and player_seated: continue
        LightPass.pool(self,gradient,foot.round(),Vector2(46,12),Color("#190f20a5"))
    if player_position.y <= npc_position.y: _player()
    _draw_actor(BELEN_WALK,BELEN_IDLE,BELEN_SIT,npc_position,npc_direction,npc_anim,npc_seated,npc_walking)
    if player_position.y > npc_position.y: _player()
    LightPass.light(self,gradient,scene_id=="room")
    if debug_navigation: _overlay()
    if started and not show_dialogue and not show_help and not debug_navigation: _render_hud()
    if not started:
        _rect(Rect2(128,91,386,169),Color('#272831f5'))
        draw_rect(Rect2(128,91,386,169),GOLD,false,2)
        _text('THE PIANIST',225,138,29,GOLD)
        _text('              NEW BEGINNING',160,177,17,CREAM)
        _text('        Manchester   ·   0.3.2 dev',181,199,15,MIST)
        _rect(Rect2(257,215,132,34),Color('#527976'))
        _text('START',294,239,20,CREAM)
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
