extends Node2D
## The Pianist / Milestone 1. All code and sprites authored new for this project.
## Single renderer and actor frame contract: 16x16 tiles, 24x32 figures, 96x96 portraits.

const VIEW = Vector2(320,180)
const FRAME = Vector2(24,32)
const MOVE_SPEED = 65.0
const INK = Color('#292733')
const CREAM = Color('#f6e5c4')
const GOLD = Color('#e6b96b')
const SHADE = Color(0.13,0.12,0.17,0.92)
const BG_ROOM = preload('res://assets/room.png')
const BG_COURT = preload('res://assets/courtyard.png')
const PIANIST_WALK = preload('res://assets/pianist_walk.png')
const PIANIST_SIT = preload('res://assets/pianist_sit.png')
const BELEN_WALK = preload('res://assets/belen_walk.png')
const BELEN_SIT = preload('res://assets/belen_sit.png')
const FACE_PLAYER = preload('res://assets/pianist_thoughtful.png')
const FACE_VISITOR = preload('res://assets/belen_happy.png')

var scene_id := 'room'
var player_position := Vector2(160,128)
var player_direction := 0
var player_anim := 0.0
var player_walking := false
var player_seated := false
var seat_type := ''
var npc_position := Vector2(214,124)
var npc_direction := 6
var npc_anim := 0.0
var npc_motion := 0.0
var npc_seated := false
var started := false
var show_dialogue := false
var dialogue_speaker := ''
var dialogue_text := ''
var control_joystick_id := -1
var joystick_vec := Vector2.ZERO
var mouse_joystick := false
var transition_lock := 0.0
var sound_on := true
var show_help := false
var play_piano := false
var toast := ''
var toast_seconds := 0.0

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
    if joystick_vec.length() > 0.12: result = joystick_vec
    return result.normalized() if result.length() > 1.0 else result

func _dir_from_vector(v: Vector2) -> int:
    var x := signf(v.x)
    var y := signf(v.y)
    if y > 0: return 1 if x > 0 else (7 if x < 0 else 0)
    if y < 0: return 3 if x > 0 else (5 if x < 0 else 4)
    return 2 if x > 0 else 6

func _try_position(at: Vector2) -> bool:
    if at.x < 18.0 or at.x > 302.0 or at.y < 59.0 or at.y > 152.0:
        return false
    if scene_id == 'room':
        if Rect2(34,65,75,37).has_point(at): return false  # couch footprint
        if Rect2(226,62,54,39).has_point(at): return false  # piano footprint
        if Rect2(127,89,54,26).has_point(at): return false  # table footprint
        if Rect2(287,78,19,32).has_point(at): return false  # plant
    else:
        if Rect2(112,67,79,31).has_point(at): return false  # bench
        if Rect2(13,40,25,55).has_point(at): return false
        if Rect2(282,40,25,55).has_point(at): return false
        if at.distance_to(npc_position) < 11.0: return false
    return true

func _process(delta: float) -> void:
    if not started: return
    transition_lock = maxf(0.0,transition_lock-delta)
    toast_seconds = maxf(0.0,toast_seconds-delta)
    if show_help or show_dialogue: 
        queue_redraw()
        return
    var v := _move_vector()
    player_walking = not player_seated and v.length() > 0.16
    if player_seated and v.length() > 0.25:
        player_seated = false
        play_piano = false
        seat_type = ''
        player_walking = true
    if player_walking:
        player_direction = _dir_from_vector(v)
        player_anim += delta*7.0
        var proposed := player_position + v*delta*MOVE_SPEED
        if _try_position(Vector2(proposed.x,player_position.y)): player_position.x = proposed.x
        if _try_position(Vector2(player_position.x,proposed.y)): player_position.y = proposed.y
    else:
        player_anim = 0.0
    if scene_id == 'courtyard':
        npc_motion += delta
        # A tiny AI demonstration using the SAME actor atlas and walk cadence.
        if not npc_seated:
            var target_x := 214.0 + sin(npc_motion*0.52)*18.0
            var diff := target_x - npc_position.x
            npc_position.x += clampf(diff,-17.0*delta,17.0*delta)
            if absf(diff)>0.3:
                npc_direction = 2 if diff>0 else 6
                npc_anim += delta*7.0
    if transition_lock <= 0.0 and player_position.y > 148.0 and absf(player_position.x-160)<17.0:
        if v.y > 0.1: _switch_location()
    queue_redraw()

func _switch_location() -> void:
    scene_id = 'courtyard' if scene_id == 'room' else 'room'
    player_position = Vector2(160,132)
    player_direction = 4
    player_seated = false
    seat_type = ''
    transition_lock = 1.1
    show_dialogue = false
    toast = 'COURTYARD' if scene_id == 'courtyard' else 'APARTMENT'
    toast_seconds = 1.9

func _target() -> String:
    if scene_id == 'room':
        if player_position.distance_to(Vector2(71,111)) < 34.0: return 'sofa'
        if player_position.distance_to(Vector2(245,105)) < 35.0: return 'piano'
    else:
        if player_position.distance_to(npc_position) < 29.0: return 'belen'
        if player_position.distance_to(Vector2(150,106)) < 37.0: return 'bench'
    return ''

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
        player_seated = false
        play_piano = false
        seat_type = ''
        return
    var target := _target()
    match target:
        'belen':
            dialogue_speaker = 'BELEN'
            dialogue_text = 'Same world. Same pixels.\nFinally, we look like we belong here.'
            show_dialogue = true
        'sofa':
            player_seated = true
            seat_type = target
            player_position = Vector2(72,106)
            player_direction = 0
        'piano':
            player_seated = true
            seat_type = target
            player_position = Vector2(218,105)
            player_direction = 2
            play_piano = true
            toast = 'A quiet moment at the keys.'
            toast_seconds = 2.4
        'bench':
            player_seated = true
            seat_type = target
            player_position = Vector2(150,105)
            player_direction = 0
        _:
            toast = 'Move closer to an object.'
            toast_seconds = 1.3

func _press_at(pos: Vector2) -> void:
    if not started:
        started = true
        return
    if show_help or show_dialogue:
        show_help = false
        show_dialogue = false
        return
    if pos.x>271 and pos.y>112:
        _act()
    elif pos.x>268 and pos.y<31:
        show_help = true
    elif pos.x<37 and pos.y<31:
        sound_on = not sound_on

func _input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        match event.keycode:
            KEY_ENTER,KEY_SPACE,KEY_E:
                _act()
            KEY_ESCAPE:
                if show_dialogue:
                    show_dialogue = false
                elif show_help:
                    show_help = false
                else:
                    show_help = true
            KEY_M:
                sound_on = not sound_on
        queue_redraw()
    elif event is InputEventScreenTouch:
        var p := event.position
        if event.pressed:
            if p.x<70 and p.y>103 and started and not show_dialogue:
                control_joystick_id = event.index
                joystick_vec = (p-Vector2(35,146)).limit_length(23)/23.0
            else: _press_at(p)
        elif event.index == control_joystick_id:
            control_joystick_id = -1
            joystick_vec = Vector2.ZERO
        queue_redraw()
    elif event is InputEventScreenDrag and event.index == control_joystick_id:
        joystick_vec = (event.position-Vector2(35,146)).limit_length(23)/23.0
        queue_redraw()
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.pressed:
            if event.position.x < 70 and event.position.y>103 and started:
                mouse_joystick=true
                joystick_vec=(event.position-Vector2(35,146)).limit_length(23)/23.0
            else:_press_at(event.position)
        else:
            mouse_joystick=false
            joystick_vec=Vector2.ZERO
        queue_redraw()
    elif event is InputEventMouseMotion and mouse_joystick:
        joystick_vec=(event.position-Vector2(35,146)).limit_length(23)/23.0

func _text(s:String, x:float, y:float, size:int=9, tint:Color=CREAM) -> void:
    draw_string(ThemeDB.fallback_font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,tint)

func _rect(r:Rect2,c:Color) -> void:
    draw_rect(r,c,true)

func _draw_actor(sprite:Texture2D, seated:Texture2D, pos:Vector2, dir:int, anim:float, sitting:bool) -> void:
    var xx := roundf(pos.x)-12.0
    var yy := roundf(pos.y)-30.0
    # The same 24x32 frame footprint governs walking and furniture poses.
    if sitting:
        draw_texture_rect(seated,Rect2(xx,yy,24,32),false)
    else:
        var idx := int(anim)%4
        draw_texture_rect_region(sprite,Rect2(xx,yy,24,32),Rect2(idx*24,dir*32,24,32))

func _draw() -> void:
    draw_texture(BG_ROOM if scene_id=='room' else BG_COURT,Vector2.ZERO)
    if scene_id == 'room':
        _draw_actor(PIANIST_WALK,PIANIST_SIT,player_position,player_direction,player_anim,player_seated)
    else:
        # Unified sorting of independently moving characters by their feet.
        if player_position.y <= npc_position.y:
            _draw_actor(PIANIST_WALK,PIANIST_SIT,player_position,player_direction,player_anim,player_seated)
            _draw_actor(BELEN_WALK,BELEN_SIT,npc_position,npc_direction,npc_anim,npc_seated)
        else:
            _draw_actor(BELEN_WALK,BELEN_SIT,npc_position,npc_direction,npc_anim,npc_seated)
            _draw_actor(PIANIST_WALK,PIANIST_SIT,player_position,player_direction,player_anim,player_seated)
    _rect(Rect2(4,4,126,17),SHADE)
    _text('THE PIANIST  |  NEW BEGINNING',10,15,8,CREAM)
    if not started:
        _rect(Rect2(52,37,216,117),Color('#292733ee'))
        draw_rect(Rect2(52,37,216,117),GOLD,false,1.0)
        _text('THE PIANIST',106,64,15,GOLD)
        _text('A cohesive world, built from zero.',71,81,9,CREAM)
        _text('Eight-direction pixel RPG prototype',69,94,8,Color('#a8b7cb'))
        _rect(Rect2(119,111,82,27),Color('#78866b'))
        _text('START',141,129,12,CREAM)
        return
    # World status / small sound button
    _rect(Rect2(5,24,69,13),SHADE)
    _text('APT' if scene_id=='room' else 'COURTYARD',10,33,8,GOLD)
    _rect(Rect2(275,5,39,19),SHADE)
    _text('? HELP',282,17,8,CREAM)
    _rect(Rect2(5,40,30,15),SHADE)
    _text('SND' if sound_on else 'MUTE',10,51,7,CREAM)
    # Joystick - drawn in game pixels so screen scaling is consistent
    draw_circle(Vector2(35,146),24,Color(0.13,0.14,0.19,0.65))
    draw_arc(Vector2(35,146),24,0.0,TAU,32,Color('#e5dcc3aa'),1.0)
    draw_circle(Vector2(35,146)+joystick_vec*11,10,Color('#e5dcc3a0'))
    # Interaction button
    draw_circle(Vector2(285,146),27,Color(0.13,0.14,0.19,0.72))
    draw_arc(Vector2(285,146),27,0.0,TAU,32,Color('#e6b96bcc'),1.0)
    _text('ACT',274,150,10,CREAM)
    if _target() != '' or player_seated:
        var label_text := 'STAND UP' if player_seated else ('TALK' if _target()=='belen' else ('PLAY' if _target()=='piano' else 'SIT'))
        _rect(Rect2(130,152,61,17),SHADE)
        _text(label_text,139,164,9,GOLD)
    if toast_seconds > 0.0 and not show_dialogue:
        _rect(Rect2(87,21,145,17),SHADE)
        _text(toast,94,33,8,CREAM)
    if show_dialogue:
        _rect(Rect2(4,99,312,77),Color('#292733f5'))
        draw_rect(Rect2(4,99,312,77),GOLD,false,1.0)
        draw_texture_rect(FACE_VISITOR if dialogue_speaker=='BELEN' else FACE_PLAYER,Rect2(10,106,62,62),false)
        _text(dialogue_speaker,80,119,12,GOLD)
        var lines := dialogue_text.split('\n')
        for i in range(lines.size()): _text(lines[i],80,137+i*13,9,CREAM)
        _text('TAP / ACT TO CONTINUE',161,167,8,Color('#a8b7cb'))
    if show_help:
        _rect(Rect2(26,24,268,131),Color('#292733f5'))
        draw_rect(Rect2(26,24,268,131),GOLD,false,1)
        _text('HOW TO PLAY',37,44,13,GOLD)
        _text('Move: touch joystick or WASD / arrows',37,67,9,CREAM)
        _text('Interact: ACT, E, Space or Enter',37,82,9,CREAM)
        _text('Walk south through gate to switch areas.',37,97,9,CREAM)
        _text('Sit on sofa or bench. Talk to Belen.',37,112,9,CREAM)
        _text('Tap anywhere to close.',37,140,9,GOLD)