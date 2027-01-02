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
    for d in range(8):
        var v = [Vector2(0,1),Vector2(1,1),Vector2(1,0),Vector2(1,-1),Vector2(0,-1),Vector2(-1,-1),Vector2(-1,0),Vector2(-1,1)][d]
        assert(game._dir_from_vector(v)==d)
    for who in ['pianist','belen']:
        var walk = load('res://assets/'+who+'_walk.png')
        assert(walk.get_width()==288 and walk.get_height()==512)
        var idle = load('res://assets/'+who+'_idle.png')
        assert(idle.get_width()==48 and idle.get_height()==512)
        var sit = load('res://assets/'+who+'_sit.png')
        assert(sit.get_width()==48 and sit.get_height()==64)
        for face in ['neutral','happy','thoughtful','surprised','angry']:
            var portrait = load('res://assets/'+who+'_'+face+'.png')
            assert(portrait.get_width()==192 and portrait.get_height()==192)
    assert(load('res://assets/room.png').get_width()==640)
    assert(load('res://assets/courtyard.png').get_height()==360)
    game.started = true
    assert(game._try_position(Vector2(332,280)))
    assert(not game._try_position(Vector2(150,170)))
    assert(not game._try_position(Vector2(382,180)))
    game.player_position=Vector2(369,285)
    assert(game._target()=='belen')
    game._act()
    assert(game.show_dialogue)
    game._act()
    assert(not game.show_dialogue)
    game._switch_location()
    assert(game.scene_id=='courtyard')
    assert(not game._try_position(Vector2(125,190)))
    game._switch_location()
    assert(game.scene_id=='room')
    print('MILESTONE2_SMOKE_OK')
    quit(0)
