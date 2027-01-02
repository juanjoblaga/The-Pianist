extends Node2D
## The Pianist: New Beginning / unified visual-quality milestone 2.
## Original shared art contract: 640x360 world, 32px map grid, 48x64 actor,
## 8 directions x 6 distinct walk frames, 192x192 portraits.

const VIEW = Vector2(640, 360)
const FRAME = Vector2(48, 64)
const MOVE_SPEED = 112.0
const INK = Color('#272835')
const CREAM = Color('#f6ead3')
const GOLD = Color('#e5b66e')
const SHADE = Color(0.10, 0.13, 0.19, 0.91)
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

var scene_id := 'room'
var player_position := Vector2(403, 233)
var player_direction := 0
var player_anim := 0.0
var player_walking := false
var player_seated := false
var seat_type := ''
var npc_position := Vector2(309, 228)
var npc_direction := 0
var npc_anim := 0.0
var npc_walking := false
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
    # Collision is floor-based, not an image mask: NO giant foreground patches.
    if scene_id == 'room':
        if at.x < 69.0 or at.x > 573.0 or at.y < 172.0 or at.y > 320.0:
            return false
        if Rect2(93, 130, 195, 106).has_point(at): return false # sofa
        if Rect2(168, 187, 90, 43).has_point(at): return false # table
        if Rect2(348, 119, 56, 103).has_point(at): return false # piano
        if Rect2(439, 110, 135, 110).has_point(at): return false # bed
        if Rect2(216, 248, 121, 51).has_point(at): return false # dining table
        if Rect2(58, 280, 168, 52).has_point(at): return false # kitchen
        if Rect2(431, 239, 157, 100).has_point(at): return false # bathroom
        if at.distance_to(npc_position) < 21.0: return false
    else:
        if at.x < 36.0 or at.x > 610.0 or at.y < 240.0 or at.y > 339.0:
            return false
        if Rect2(139, 152, 208, 102).has_point(at): return false # shelter/bench
        if Rect2(349, 168, 43, 87).has_point(at): return false # ticket machine
        if at.distance_to(npc_position) < 21.0: return false
    return true

func _process(delta: float) -> void:
    if not started: return
    transition_lock = maxf(0.0, transition_lock - delta)
    toast_seconds = maxf(0.0, toast_seconds - delta)
    if show_help or show_dialogue:
        queue_redraw()
        return
    var v := _move_vector()
    player_walking = not player_seated and v.length() > 0.16
    if player_seated and v.length() > 0.25:
        _stand_up()
        player_walking = true
    if player_walking:
        player_direction = _dir_from_vector(v)
        player_anim += delta * 8.0
        var proposed := player_position + v * delta * MOVE_SPEED
        if _try_position(Vector2(proposed.x, player_position.y)):
            player_position.x = proposed.x
        if _try_position(Vector2(player_position.x, proposed.y)):
            player_position.y = proposed.y
    else:
        player_anim = 0.0
    npc_motion += delta
    # For this style milestone, NPC uses the same rig and six-step cadence.
    # Movement is deliberately limited to safe open ground in either scene.
    if not npc_seated:
        var center_x := 309.0 if scene_id == 'room' else 281.0
        var span := 12.0 if scene_id == 'room' else 24.0
        var dest_x := center_x + sin(npc_motion * 0.53) * span
        var diff := dest_x - npc_position.x
        npc_walking = absf(diff) > 0.35
        if npc_walking:
            var next_x := npc_position.x + clampf(diff, -25.0 * delta, 25.0 * delta)
            if absf(next_x - player_position.x) > 24.0 or absf(npc_position.y - player_position.y) > 26.0:
                npc_position.x = next_x
            npc_direction = 2 if diff > 0 else 6
            npc_anim += delta * 8.0
    if transition_lock <= 0.0 and player_position.y > 313.0 and absf(player_position.x-359.0) < 35.0:
        if v.y > 0.12: _switch_location()
    queue_redraw()

func _switch_location() -> void:
    scene_id = 'courtyard' if scene_id == 'room' else 'room'
    player_position = Vector2(358, 305) if scene_id == 'courtyard' else Vector2(358, 304)
    npc_position = Vector2(281, 283) if scene_id == 'courtyard' else Vector2(309, 228)
    player_direction = 4
    player_seated = false
    seat_type = ''
    npc_motion = 0.0
    transition_lock = 1.0
    show_dialogue = false
    toast = 'COURTYARD' if scene_id == 'courtyard' else 'APARTMENT'
    toast_seconds = 2.0

func _target() -> String:
    if player_position.distance_to(npc_position) < 52.0:
        return 'belen'
    if scene_id == 'room':
        if player_position.distance_to(Vector2(293, 222)) < 53.0: return 'sofa'
        if player_position.distance_to(Vector2(338, 221)) < 49.0: return 'piano'
        if player_position.distance_to(Vector2(434, 222)) < 48.0: return 'bed'
    else:
        if player_position.distance_to(Vector2(262, 264)) < 48.0: return 'bench'
    return ''

func _stand_up() -> void:
    # Relocate the feet to a walkable tile before restoring collision.
    match seat_type:
        'sofa': player_position = Vector2(287, 241)
        'piano': player_position = Vector2(337, 226)
        'bed': player_position = Vector2(431, 228)
        'bench': player_position = Vector2(337, 267)
    player_seated = false
    play_piano = false
    seat_type = ''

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
    match target:
        'belen':
            dialogue_speaker = 'BELEN'
            dialogue_text = 'Look at us. Same world. Same pixels.\nEven the little details finally belong.'
            show_dialogue = true
        'sofa':
            player_seated = true
            seat_type = target
            player_position = Vector2(263, 189)
            player_direction = 0
        'piano':
            player_seated = true
            seat_type = target
            player_position = Vector2(332, 202)
            player_direction = 2
            play_piano = true
            toast = 'Just a few notes...'
            toast_seconds = 2.6
        'bed':
            player_seated = true
            seat_type = target
            player_position = Vector2(447, 208)
            player_direction = 0
        'bench':
            player_seated = true
            seat_type = target
            player_position = Vector2(273, 253)
            player_direction = 0
        _:
            toast = 'Move closer to an object.'
            toast_seconds = 1.7

func _press_at(pos: Vector2) -> void:
    if not started:
        started = true
        return
    if show_help or show_dialogue:
        show_help = false
        show_dialogue = false
        return
    if pos.x > 531 and pos.y > 260:
        _act()
    elif pos.x > 538 and pos.y < 54:
        show_help = true
    elif pos.x < 63 and pos.y < 54:
        sound_on = not sound_on

func _input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        match event.keycode:
            KEY_ENTER, KEY_SPACE, KEY_E:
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
        var p = event.position
        if event.pressed:
            if p.x < 126 and p.y > 244 and started and not show_dialogue:
                control_joystick_id = event.index
                joystick_vec = (p - Vector2(69, 299)).limit_length(45) / 45.0
            else:
                _press_at(p)
        elif event.index == control_joystick_id:
            control_joystick_id = -1
            joystick_vec = Vector2.ZERO
        queue_redraw()
    elif event is InputEventScreenDrag and event.index == control_joystick_id:
        joystick_vec = (event.position - Vector2(69, 299)).limit_length(45) / 45.0
        queue_redraw()
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.pressed:
            if event.position.x < 126 and event.position.y > 244 and started:
                mouse_joystick = true
                joystick_vec = (event.position - Vector2(69, 299)).limit_length(45) / 45.0
            else:
                _press_at(event.position)
        else:
            mouse_joystick = false
            joystick_vec = Vector2.ZERO
        queue_redraw()
    elif event is InputEventMouseMotion and mouse_joystick:
        joystick_vec = (event.position - Vector2(69, 299)).limit_length(45) / 45.0

func _text(s: String, x: float, y: float, size: int = 15, tint: Color = CREAM) -> void:
    draw_string(ThemeDB.fallback_font, Vector2(x, y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)

func _rect(r: Rect2, color: Color) -> void:
    draw_rect(r, color, true)

func _draw_actor(sprite: Texture2D, idle: Texture2D, seated: Texture2D, pos: Vector2, dir: int, anim: float, sitting: bool, walking: bool) -> void:
    var xx := roundf(pos.x) - 24.0
    var yy := roundf(pos.y) - 62.0
    if sitting:
        draw_texture_rect(seated, Rect2(xx, yy, 48, 64), false)
    elif walking:
        var idx := int(anim) % 6
        draw_texture_rect_region(sprite, Rect2(xx, yy, 48, 64), Rect2(idx * 48, dir * 64, 48, 64))
    else:
        draw_texture_rect_region(idle, Rect2(xx, yy, 48, 64), Rect2(0, dir * 64, 48, 64))

func _draw() -> void:
    draw_texture(BG_ROOM if scene_id == 'room' else BG_COURT, Vector2.ZERO)
    # Both figures share one atlas contract, scale, light direction and depth policy.
    if player_position.y <= npc_position.y:
        _draw_actor(PIANIST_WALK, PIANIST_IDLE, PIANIST_SIT, player_position, player_direction, player_anim, player_seated, player_walking)
        _draw_actor(BELEN_WALK, BELEN_IDLE, BELEN_SIT, npc_position, npc_direction, npc_anim, npc_seated, npc_walking)
    else:
        _draw_actor(BELEN_WALK, BELEN_IDLE, BELEN_SIT, npc_position, npc_direction, npc_anim, npc_seated, npc_walking)
        _draw_actor(PIANIST_WALK, PIANIST_IDLE, PIANIST_SIT, player_position, player_direction, player_anim, player_seated, player_walking)
    # Interface: consistent pixel proportions, semi-transparent navy and amber edges.
    _rect(Rect2(7, 7, 258, 37), SHADE)
    draw_rect(Rect2(7, 7, 258, 37), GOLD, false, 1.0)
    _text('THE PIANIST', 19, 26, 17, CREAM)
    _text('NEW BEGINNING  /  ART BIBLE 02', 19, 38, 11, GOLD)
    if not started:
        _rect(Rect2(110, 83, 420, 190), Color('#272835f5'))
        draw_rect(Rect2(110, 83, 420, 190), GOLD, false, 2.0)
        _text('THE PIANIST', 255, 119, 24, GOLD)
        _text('A richer world, designed as one.', 187, 155, 18, CREAM)
        _text('Original pixel art   /   shared animation system', 154, 185, 13, Color('#a6b0bd'))
        _rect(Rect2(265, 211, 110, 38), Color('#5f806b'))
        _text('START', 289, 238, 21, CREAM)
        return
    _rect(Rect2(7, 49, 108, 24), SHADE)
    _text('APARTMENT' if scene_id == 'room' else 'COURTYARD', 18, 66, 14, GOLD)
    _rect(Rect2(558, 7, 76, 35), SHADE)
    draw_rect(Rect2(558, 7, 76, 35), GOLD, false, 1.0)
    _text('?  HELP', 568, 29, 15, CREAM)
    _rect(Rect2(7, 78, 59, 24), SHADE)
    _text('SOUND' if sound_on else 'MUTE', 16, 95, 12, CREAM)
    # Touch controls are small enough not to erase the scene.
    draw_circle(Vector2(69, 299), 43, Color(0.13, 0.14, 0.19, 0.53))
    draw_arc(Vector2(69, 299), 43, 0.0, TAU, 48, Color('#e9d8b8aa'), 2)
    draw_circle(Vector2(69, 299) + joystick_vec * 23, 16, Color('#e9d8b8b2'))
    draw_circle(Vector2(574, 299), 45, Color(0.13, 0.14, 0.19, 0.65))
    draw_arc(Vector2(574, 299), 45, 0.0, TAU, 48, Color('#e5b66ecc'), 2)
    _text('ACT', 553, 306, 17, CREAM)
    if _target() != '' or player_seated:
        var target_label := _target()
        var label_text := 'STAND' if player_seated else ('TALK' if target_label == 'belen' else ('PLAY' if target_label == 'piano' else 'SIT'))
        _rect(Rect2(287, 320, 81, 24), SHADE)
        draw_rect(Rect2(287, 320, 81, 24), GOLD, false, 1.0)
        _text(label_text, 302, 336, 15, GOLD)
    if toast_seconds > 0.0 and not show_dialogue:
        _rect(Rect2(226, 57, 214, 27), SHADE)
        _text(toast, 239, 76, 15, CREAM)
    if show_dialogue:
        _rect(Rect2(28, 230, 584, 121), Color('#252b37f5'))
        draw_rect(Rect2(28, 230, 584, 121), GOLD, false, 2.0)
        draw_texture_rect(FACE_VISITOR if dialogue_speaker == 'BELEN' else FACE_PLAYER, Rect2(42, 243, 96, 96), false)
        _text(dialogue_speaker, 156, 262, 20, GOLD)
        var lines := dialogue_text.split('\n')
        for i in range(lines.size()): _text(lines[i], 156, 294 + i * 22, 16, CREAM)
        _text('TAP / ACT TO CONTINUE', 387, 335, 12, Color('#a6b0bd'))
    if show_help:
        _rect(Rect2(65, 72, 510, 225), Color('#272835f5'))
        draw_rect(Rect2(65, 72, 510, 225), GOLD, false, 2)
        _text('HOW TO PLAY', 92, 113, 24, GOLD)
        _text('Move: touch joystick or WASD / arrow keys', 92, 152, 16, CREAM)
        _text('Interact: ACT, E, Space or Enter', 92, 181, 16, CREAM)
        _text('Walk south through gate to switch areas.', 92, 210, 16, CREAM)
        _text('Sit on sofa or bench. Talk to Belen.', 92, 239, 16, CREAM)
        _text('Tap anywhere to close.', 92, 274, 16, GOLD)
