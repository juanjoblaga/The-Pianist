extends SceneTree

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var game = load("res://scenes/main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.started = true
    for fixture in [
        ["room", "sofa", Vector2(270, 240)],
        ["room", "piano", Vector2(318, 221)],
        ["room", "bed", Vector2(430, 240)],
        ["courtyard", "bench", Vector2(219, 232)]
    ]:
        if game.scene_id != fixture[0]:
            game._switch_location()
        game.npc_position = Vector2(400, 280)
        for i in range(20):
            game.player_position = fixture[2]
            if not game._try_position(game.player_position) or game._target() != fixture[1]:
                push_error("Invalid interaction fixture: " + str(fixture))
                quit(1)
                return
            game._act()
            if not game.player_seated:
                push_error("Failed to enter " + fixture[1])
                quit(1)
                return
            if game.show_dialogue:
                game._act()
            game._act()
            if game.player_seated or game.play_piano or not game._try_position(game.player_position):
                push_error("Unsafe exit: " + fixture[1])
                quit(1)
                return
    print("INTERACTION_REGRESSION_OK")
    quit(0)
