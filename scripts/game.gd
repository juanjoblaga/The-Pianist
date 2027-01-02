extends Node2D
## The Pianist: New Beginning / Milestone 2.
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
var player_seated := false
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
var show_help := false
var play_piano := false
var toast := ''
var toast_seconds := 0.0
var dialogue_count := 0

func _ready() -> void:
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
        if _try_position(player_position + Vector2(step.x, 0)):
            player_position.x += step.x
        if _try_position(player_position + Vector2(0, step.y)):
            player_position.y += step.y

func _try_position(at: Vector2) -> bool:
    if scene_id == 'room':
        if at.x < 73.0 or at.x > 571.0 or at.y < 115.0 or at.y > 335.0: return false
        if Rect2(96, 142, 165, 75).has_point(at): return false   # sofa
        if Rect2(150, 195, 101, 43).has_point(at): return false   # coffee table
        if Rect2(333, 119, 98, 117).has_point(at): return false   # piano
        if Rect2(436, 120, 139, 120).has_point(at): return false  # bed
        if Rect2(65, 256, 169, 65).has_point(at): return false   # kitchen
        if Rect2(239, 248, 87, 52).has_point(at): return false   # dining table
        if Rect2(435, 246, 157, 85).has_point(at): return false  # bathroom
    else:
        if at.x < 55.0 or at.x > 586.0 or at.y < 219.0 or at.y > 334.0: return false
        if Rect2(317, 158, 53, 65).has_point(at): return false   # ticket machine
        if at.distance_to(npc_position) < 27.0: return false
    return true

func _process(delta: float) -> void:
    if not started: return
    transition_lock = maxf(0.0, transition_lock-delta)
    toast_seconds = maxf(0.0, toast_seconds-delta)
    if show_help or show_dialogue:
        player_walking = false
        player_anim = 0.0
        queue_redraw()
        return
    var v := _move_vector()
    player_walking = not player_seated and v.length() > 0.14
    if player_seated and v.length() > 0.23:
        _stand_up()
        player_walking = true
    if player_walking:
        player_direction = _dir_from_vector(v)
        player_anim += delta*9.0
        var before := player_position
        _move_with_collision(v * minf(delta, 0.1) * MOVE_SPEED)
        player_walking = player_position.distance_squared_to(before) > 0.0001
    else:
        player_anim = 0.0
    npc_motion += delta
    if not npc_seated:
        var center_x := 407.0 if scene_id == 'room' else 403.0
        var amplitude := 15.0 if scene_id == 'room' else 22.0
        var target_x := center_x + sin(npc_motion*0.43)*amplitude
        var diff := target_x - npc_position.x
        npc_walking = absf(diff)>1.3
        npc_position.x += clampf(diff,-17.0*delta,17.0*delta)
        if npc_walking:
            npc_direction = 2 if diff>0 else 6
            npc_anim += delta*8.0
        else:
            npc_direction = 6
            npc_anim = 0.0
    if transition_lock <= 0.0 and player_position.y > 329.0 and absf(player_position.x-323)<26.0:
        if v.y > 0.1: _switch_location()
    queue_redraw()

func _reset_touch_input() -> void:
    control_joystick_id = -1
    mouse_joystick = false
    joystick_vec = Vector2.ZERO

func _notification(what: int) -> void:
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
    show_dialogue = false
    toast = 'NEW ISLINGTON' if scene_id=='courtyard' else 'THE APARTMENT'
    toast_seconds = 2.4

func _target() -> String:
    if player_seated: return seat_type
    var candidates: Array = [["belen", npc_position, 55.0]]
    if scene_id == 'room':
        candidates.append_array([["sofa", Vector2(270, 218), 52.0], ["piano", Vector2(318, 221), 49.0], ["bed", Vector2(430, 236), 50.0]])
    else:
        candidates.append(["bench", Vector2(219, 232), 57.0])
    var best := ""
    var best_distance := INF
    for candidate in candidates:
        var distance := player_position.distance_to(candidate[1])
        if distance < candidate[2] and distance < best_distance:
            best = candidate[0]
            best_distance = distance
    return best

func _act() -> void:
    if not started:
        started = true
        return
    if show_help:
        show_help = false
        return
    if show_dialogue:
        show_dialogue = false
        return
    if player_seated:
        _stand_up()
        return
    var target := _target()
    if target != '':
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
            show_dialogue = true
        'sofa', 'bench', 'bed':
            seat_return_position = player_position
            player_seated = true
            seat_type = target
            player_position = Vector2(197, 200) if target=='sofa' else (Vector2(224, 214) if target=='bench' else Vector2(513, 195))
            player_direction = 0
            toast = 'A moment to rest.'
            toast_seconds = 1.8
        'piano':
            seat_return_position = player_position
            player_seated = true
            seat_type = target
            player_position = Vector2(326, 211)
            player_direction = 2
            play_piano = true
            dialogue_speaker = 'THE PIANIST'
            dialogue_text = 'One phrase. Just one more.\nMaybe this time it will sing.'
            portrait_kind = 'thoughtful'
            show_dialogue = true
        _:
            toast = 'Move closer to something.'
            toast_seconds = 1.4

func _press_at(pos: Vector2) -> void:
    if not started:
        started = true
        return
    if show_help or show_dialogue:
        show_help = false
        show_dialogue = false
        return
    if pos.x>526 and pos.y>240:
        _act()
    elif pos.x>543 and pos.y<59:
        _reset_touch_input()
        show_help = true
    elif pos.x<82 and pos.y<58:
        sound_on = not sound_on

func _input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        match event.keycode:
            KEY_ENTER, KEY_SPACE, KEY_E: _act()
            KEY_ESCAPE:
                if show_dialogue: show_dialogue = false
                elif show_help: show_help = false
                else:
                    _reset_touch_input()
                    show_help = true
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
    _rect(Rect2(10,9,306,39),Color(0.11,0.12,0.18,0.86))
    draw_rect(Rect2(10,9,306,39),Color('#e6b365aa'),false,1)
    _text('THE PIANIST',21,30,19,GOLD)
    _text('NEW BEGINNING',166,29,15,CREAM)
    _rect(Rect2(11,51,128,26),SHADE)
    _text('APARTMENT' if scene_id=='room' else 'NEW ISLINGTON',19,70,15,GOLD)
    _rect(Rect2(545,12,86,33),SHADE)
    _text('?  HELP',555,35,17,CREAM)
    _rect(Rect2(11,79,72,29),SHADE)
    _text('SOUND' if sound_on else 'MUTED',18,99,15,CREAM)

func _render_controls() -> void:
    draw_circle(Vector2(70,290),47,Color('#272831af'))
    draw_arc(Vector2(70,290),47,0,TAU,40,Color('#e9dfc9aa'),2.0)
    draw_circle(Vector2(70,290)+joystick_vec*18,19,Color('#e9dfc9b9'))
    draw_circle(Vector2(569,289),46,Color('#272831bc'))
    draw_arc(Vector2(569,289),46,0,TAU,40,Color('#e6b365dd'),2.0)
    _text('ACT',549,295,21,CREAM)
    if _target()!='' or player_seated:
        var label_text := 'STAND' if player_seated else ('TALK' if _target()=='belen' else ('PLAY' if _target()=='piano' else 'SIT'))
        _rect(Rect2(293,323,100,27),SHADE)
        _text(label_text,310,343,15,GOLD)

func _render_dialogue() -> void:
    _rect(Rect2(18,211,605,137),Color('#222733f7'))
    draw_rect(Rect2(18,211,605,137),GOLD,false,3)
    _rect(Rect2(26,220,116,118),Color('#4c5369'))
    draw_rect(Rect2(26,220,116,118),GOLD,false,1)
    if dialogue_speaker=='BELÉN':
        draw_texture_rect(FACE_VISITOR_SMOKING if portrait_kind=='smoking' else FACE_VISITOR,Rect2(31,225,106,108),false)
    else:
        draw_texture_rect(FACE_PLAYER,Rect2(31,225,106,108),false)
    _text(dialogue_speaker,157,243,23,GOLD)
    var lines := dialogue_text.split('\n')
    for i in range(lines.size()): _text(lines[i],159,281+i*28,17,CREAM)
    _text('TAP / ACT TO CONTINUE',397,333,14,MIST)

func _draw() -> void:
    draw_texture(BG_ROOM if scene_id=='room' else BG_COURT,Vector2.ZERO)
    # One world camera, matching art size; depth order only by feet, no opaque patches.
    if player_position.y <= npc_position.y:
        _draw_actor(PIANIST_WALK,PIANIST_IDLE,PIANIST_SIT,player_position,player_direction,player_anim,player_seated,player_walking)
        _draw_actor(BELEN_WALK,BELEN_IDLE,BELEN_SIT,npc_position,npc_direction,npc_anim,npc_seated,npc_walking)
    else:
        _draw_actor(BELEN_WALK,BELEN_IDLE,BELEN_SIT,npc_position,npc_direction,npc_anim,npc_seated,npc_walking)
        _draw_actor(PIANIST_WALK,PIANIST_IDLE,PIANIST_SIT,player_position,player_direction,player_anim,player_seated,player_walking)
    _render_hud()
    if not started:
        _rect(Rect2(128,91,386,169),Color('#272831f5'))
        draw_rect(Rect2(128,91,386,169),GOLD,false,2)
        _text('THE PIANIST',225,138,29,GOLD)
        _text('ONE WORLD  ·  ONE ART LANGUAGE',160,177,17,CREAM)
        _text('Milestone 2  —  Visual quality scene',181,199,15,MIST)
        _rect(Rect2(257,215,132,34),Color('#527976'))
        _text('START',294,239,20,CREAM)
        return
    _render_controls()
    if toast_seconds>0.0 and not show_dialogue:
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
        _text('Sit on the sofa, bench or bed. Play the piano.',111,219,16,CREAM)
        _text('Talk to Belén. Tap anywhere to close.',111,248,16,CREAM)
