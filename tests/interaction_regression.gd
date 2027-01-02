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
    # Exercise interrupted input and transition recovery independently of artwork.
    for i in range(20):
        game.control_joystick_id = 7
        game.mouse_joystick = true
        game.joystick_vec = Vector2.RIGHT
        game.player_walking = true
        game._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
        if game.control_joystick_id != -1 or game.mouse_joystick or game.joystick_vec != Vector2.ZERO or game.player_walking:
            push_error("Focus loss left stale movement")
            quit(1)
            return
        game.play_piano = true
        game.player_seated = true
        game.show_dialogue = true
        game._switch_location()
        if game.play_piano or game.player_seated or game.show_dialogue or not game._try_position(game.player_position):
            push_error("Scene transition left invalid state")
            quit(1)
            return
    print("INTERACTION_REGRESSION_OK")
    quit(0)
