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
    assert(game.VIEW == Vector2(640,360))
    assert(game.FRAME == Vector2(48,64))
    for i in range(8):
        var coords = [Vector2(0,1),Vector2(1,1),Vector2(1,0),Vector2(1,-1),Vector2(0,-1),Vector2(-1,-1),Vector2(-1,0),Vector2(-1,1)]
        assert(game._dir_from_vector(coords[i]) == i)
    for actor in ['pianist','belen']:
        var atlas = load('res://assets/%s_walk.png' % actor)
        assert(atlas.get_width() == 288)
        assert(atlas.get_height() == 512)
        assert(load('res://assets/%s_idle.png' % actor).get_height() == 512)
        assert(load('res://assets/%s_sit.png' % actor).get_width() == 48)
        assert(load('res://assets/%s_sit.png' % actor).get_height() == 64)
        for mood in ['happy','neutral','thoughtful','surprised']:
            assert(load('res://assets/%s_%s.png' % [actor,mood]).get_width() == 192)
            assert(load('res://assets/%s_%s.png' % [actor,mood]).get_height() == 192)
    assert(load('res://assets/room.png').get_width() == 640)
    assert(load('res://assets/room.png').get_height() == 360)
    assert(load('res://assets/courtyard.png').get_width() == 640)
    assert(load('res://assets/courtyard.png').get_height() == 360)
    game.started = true
    game.player_position=Vector2(305,226)
    assert(game._target() == 'belen')
    game._act()
    assert(game.show_dialogue)
    game._act()
    assert(not game.show_dialogue)
    assert(not game._try_position(Vector2(370,130)))
    assert(game._try_position(Vector2(403,230)))
    game._switch_location()
    assert(game.scene_id == 'courtyard')
    assert(not game._try_position(Vector2(230,216)))
    assert(game._try_position(Vector2(440,286)))
    game._switch_location()
    assert(game.scene_id == 'room')
    print('MILESTONE2_ART_SYSTEM_SMOKE_OK')
    quit(0)
