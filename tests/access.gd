extends SceneTree
const Layout=preload("res://scripts/layout.gd")

func _initialize():
    call_deferred("run")

func explore(home:bool, start:Vector2i)->bool:
    var seen:={}
    var todo:=[start]
    seen[start]=true
    while not todo.is_empty():
        var p:Vector2i=todo.pop_back()
        for d in [Vector2i.UP,Vector2i.RIGHT,Vector2i.LEFT,Vector2i.DOWN]:
            var n:Vector2i=p+2*d
            if not seen.has(n) and Layout.valid(n,home) and Layout.valid(p+d,home):
                todo.append(n)
                seen[n]=true
    for y in range(0,360,2):
        for x in range(0,640,2):
            var point:=Vector2i(x,y)
            if Layout.valid(point,home) and not seen.has(point):
                push_error("Disconnected pocket "+str(point))
                return false
    print("reachable samples: ",seen.size())
    return true

func run():
    if not explore(true,Vector2i(332,310)) or not explore(false,Vector2i(322,290)):
        quit(1)
        return
    var g=load("res://scenes/main.tscn").instantiate()
    root.add_child(g)
    g.started=true
    g.set_process(false)
    for dir in 8:
        var v:=Vector2.DOWN.rotated(-dir*PI/4).round()
        var keys:=[]
        if v.x!=0:keys.append(KEY_LEFT if v.x<0 else KEY_RIGHT)
        if v.y!=0:keys.append(KEY_UP if v.y<0 else KEY_DOWN)
        var before:Vector2=g.player_position
        for down in [true,false]:
            for code in keys:
                var e:=InputEventKey.new()
                e.keycode=code
                e.pressed=down
                Input.parse_input_event(e)
            Input.flush_buffered_events()
            if down:g._process(0.05)
        if g.player_direction!=dir or absf(before.distance_to(g.player_position)-5.65)>0.01:
            push_error("Keyboard speed or angle "+str(dir))
            quit(1)
            return
        g._process(0.05)
        if g.player_walking:
            push_error("Stale keyboard action")
            quit(1)
            return
    print("ACCESS_OK")
    quit()
