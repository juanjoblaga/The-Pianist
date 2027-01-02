extends SceneTree
# Drive the same touch handlers and movement integrator as the Android game.
var g
var capture := false
var cycle := 0
func _initialize():
    call_deferred("run")

func check(ok: bool, label: String):
    if not ok:
        push_error("%s at %s target=%s" % [label,g.player_position,g._target()])
        quit(1)
        assert(false,label)

func touch(pos: Vector2, down: bool, finger:=1):
    var event := InputEventScreenTouch.new()
    event.index=finger
    event.pressed=down
    event.position=pos
    g._input(event)

func tap(pos:=Vector2(580,288)):
    touch(pos,true,2)
    touch(pos,false,2)

func walk(x: float,y: float):
    var dest:=Vector2(x,y)
    var center:=Vector2(70,289)
    touch(center,true)
    for i in 300:
        var diff: Vector2=dest-g.player_position
        if diff.length()<1: break
        var drag:=InputEventScreenDrag.new()
        drag.index=1
        drag.position=center+diff.normalized()*48
        g._input(drag)
        g._process(minf(1.0/60,diff.length()/113))
    touch(center,false)
    check(dest.distance_to(g.player_position)<1,"cannot walk to "+str(dest))

func shot(label: String):
    if not capture or cycle>0: return
    g.queue_redraw()
    await RenderingServer.frame_post_draw
    check(root.get_texture().get_image().save_png("res://shots/"+label+".png")==OK,"capture")

func push(dir:Vector2, limit:float):
    touch(Vector2(70,289)+dir*48,true)
    for i in 35:g._process(0.016)
    touch(Vector2(70,289),false)
    check(absf(g.player_position.dot(dir)-limit)<2.1 and not g.player_walking,"bathroom fixture "+str(limit))

func sit(id: String):
    check(g._target()==id,"expected "+id)
    if cycle==0:
        await shot(id+"-prompt")
        tap()
    else: tap(g.Layout.HITBOX[id].get_center())
    check(g.player_seated and g.seat_type==id,"seat "+id)
    if g.show_dialogue:
        await shot("piano-dialogue")
        tap()
    for tick in 14:g._process(0.016)
    await shot(id)
    if id=="piano" and cycle==0:
        for i in 10:
            g._process(0.12)
            await shot("keys-%02d"%i)
    if id in ["sofa","bed"]:
        tap(Vector2(481,289))
        check(g.pose==g.Pose.LYING,"lying")
        await shot(id+"-start")
        g._process(0.25)
        await shot(id+"-lying")
        if id=="bed":
            tap(Vector2(481,289))
            check(g.pose==g.Pose.SLEEPING,"sleep")
            g._process(0.28)
            await shot("duvet")
    tap()
    check(not g.player_seated and g._try_position(g.player_position),"exit "+id)

func door():
    walk(337,316)
    walk(323,320)
    var before:String=g.scene_id
    touch(Vector2(70,337),true)
    for i in 14:g._process(0.016)
    touch(Vector2(70,337),false)
    check(g.scene_id!=before and g._try_position(g.player_position),"door")

func run():
    capture="--capture" in OS.get_cmdline_user_args()
    if capture: DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://shots"))
    g=load("res://scenes/main.tscn").instantiate()
    root.add_child(g)
    g.set_process(false)
    await shot("opening")
    tap()
    for size in [48,54,58,62]:
        g.review_size=size
        await shot("scale-"+str(size))
    g.review_size=58
    await shot("evening")
    tap(Vector2(532,28))
    await shot("day")
    tap(Vector2(532,28))
    for lap in 2:
        cycle=lap
        await shot("home")
        g.debug_navigation=true
        await shot("geometry")
        g.debug_navigation=false
        touch(Vector2(70,240),true)
        g._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
        check(g.joystick_vec==Vector2.ZERO and g.control_joystick_id==-1,"pause")
        for i in 8:
            var dir:=Vector2.DOWN.rotated(i*PI/4)
            touch(Vector2(70,289)+dir*48,true)
            g._process(0.065)
            await shot("direction-"+str(i))
            touch(Vector2(70,289),false)
        walk(411,302)
        tap()
        check(g.show_dialogue and g.talk_at.distance_to(g.player_position)>=32,"talk at home")
        await shot("home-talk")
        tap()
        walk(461,314)
        push(Vector2.UP,-301)
        walk(461,314)
        walk(492,314)
        push(Vector2.UP,-303)
        walk(492,314)
        push(Vector2.RIGHT,508)
        check(g._target()=="","through bathroom wall")
        walk(492,304)
        await shot("bathroom")
        walk(502,308)
        walk(491,305)
        walk(350,306)
        walk(331,244)
        walk(287,232)
        walk(287,124)
        walk(177,130)
        await shot("sofa-rear")
        walk(287,124)
        walk(287,111)
        await shot("behind")
        walk(297,80)
        walk(191,82)
        await shot("balcony")
        walk(299,80)
        walk(286,216)
        walk(268,220)
        await sit("sofa")
        walk(316,220)
        await sit("piano")
        walk(313,237)
        walk(337,239)
        walk(428,241)
        walk(466,241)
        await sit("bed")
        walk(332,237)
        walk(286,232)
        walk(286,82)
        walk(247,82)
        await sit("chair")
        walk(306,80)
        walk(341,81)
        await sit("beanbag")
        walk(285,80)
        walk(285,231)
        walk(335,238)
        walk(339,319)
        walk(284,312)
        walk(284,222)
        walk(151,222)
        walk(150,284)
        await shot("kitchen")
        walk(151,222)
        walk(284,222)
        walk(284,315)
        walk(337,320)
        await door()
        await shot("station")
        tap(Vector2(532,28))
        await shot("station-day")
        tap(Vector2(532,28))
        if cycle==0:
            while fmod(g.npc_motion,23)>9.2 or fmod(g.npc_motion,23)<9.0:g._process(0.10)
            for i in 15:
                for j in 5:g._process(0.09)
                await shot("tram-%02d"%i)
        walk(219,232)
        await sit("bench")
        walk(312,290)
        walk(372,290)
        touch(Vector2(110,289),true)
        g._process(0.016)
        tap()
        check(g.joystick_vec==Vector2.ZERO and g.control_joystick_id==-1,"talk while moving")
        touch(Vector2(110,289),false)
        check(g.show_dialogue,"station dialogue")
        await shot("belen")
        tap()
        g._say("The next tram is due in a minute. Shall we walk home instead? ".repeat(6))
        check(g.pages.size()>0,"long dialogue did not wrap")
        await shot("dialogue-wrap")
        tap()
        check(g.show_dialogue,"advance")
        g._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
        check(not g.show_dialogue and g.pages.is_empty(),"Android Back cancellation")
        for i in 690:g._process(0.016)
        walk(325,292)
        for direction in [Vector2.LEFT,Vector2.UP,Vector2.RIGHT,Vector2.DOWN]:
            walk(332,325)
            if direction==Vector2.UP or direction==Vector2.LEFT:
                walk(331,236)
            if direction==Vector2.RIGHT: walk(475,325)
            var aim: Vector2=g.npc_position+direction*41
            if direction==Vector2.UP: walk(aim.x,236)
            if direction==Vector2.RIGHT: walk(475,278)
            walk(aim.x,aim.y)
            for i in 10:
                tap()
                check(g.show_dialogue,"reopen")
                if i%2==0:
                    var esc:=InputEventKey.new()
                    esc.keycode=KEY_ESCAPE
                    esc.pressed=true
                    g._input(esc)
                else: tap()
                check(not g.show_dialogue,"close")
            var out:Vector2=g.player_position+direction*8
            walk(out.x,out.y)
            if direction==Vector2.RIGHT: walk(479,322)
            if direction==Vector2.UP: walk(331,235)
        await door()
    print("JOURNEY_OK two laps, 82 station conversations")
    quit()
