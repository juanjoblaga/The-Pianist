extends SceneTree

func _initialize() -> void:
    call_deferred('_run')

func _run() -> void:
    var scene = load('res://scenes/main.tscn')
    if scene == null:
        push_error('Main scene missing')
        quit(1)
        return
    var game = scene.instantiate()
    root.add_child(game)
    await process_frame
    if not game.has_method('_switch_location'):
        push_error('Scene transitions missing')
        quit(1)
        return
    assert(game._dir_from_vector(Vector2(0,1)) == 0)
    assert(game._dir_from_vector(Vector2(1,1)) == 1)
    assert(game._dir_from_vector(Vector2(1,0)) == 2)
    assert(game._dir_from_vector(Vector2(1,-1)) == 3)
    assert(game._dir_from_vector(Vector2(0,-1)) == 4)
    assert(game._dir_from_vector(Vector2(-1,-1)) == 5)
    assert(game._dir_from_vector(Vector2(-1,0)) == 6)
    assert(game._dir_from_vector(Vector2(-1,1)) == 7)
    assert(load('res://assets/pianist_walk.png').get_width() == 96)
    assert(load('res://assets/pianist_walk.png').get_height() == 256)
    assert(load('res://assets/belen_walk.png').get_width() == 96)
    assert(load('res://assets/belen_walk.png').get_height() == 256)
    game.started = true
    game._switch_location()
    assert(game.scene_id == 'courtyard')
    game.player_position=Vector2(210,127)
    assert(game._target() == 'belen')
    game._act()
    assert(game.show_dialogue)
    game._act()
    assert(not game.show_dialogue)
    game._switch_location()
    assert(game.scene_id == 'room')
    assert(not game._try_position(Vector2(244,81)))
    assert(game._try_position(Vector2(160,129)))
    print('MILESTONE1_SMOKE_OK')
    quit(0)
