extends Node3D

var player: CharacterBody3D

func _ready() -> void:
    _make_ground()
    _make_buildings()
    _make_player()
    _make_hud()

func _make_ground() -> void:
    var ground := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(160, 160)
    ground.mesh = plane
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.30, 0.40, 0.30)
    ground.material_override = material
    add_child(ground)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-45, -30, 0)
    sun.light_energy = 1.1
    add_child(sun)

func _make_buildings() -> void:
    for x in range(-4, 5):
        for z in range(-4, 5):
            if abs(x) < 2 and abs(z) < 2:
                continue
            var h := 5.0 + float((abs(x * 3 + z * 7)) % 4) * 2.0
            var body := StaticBody3D.new()
            body.position = Vector3(x * 16, h / 2.0, z * 16)
            var mesh := MeshInstance3D.new()
            var cube := BoxMesh.new()
            cube.size = Vector3(9, h, 9)
            mesh.mesh = cube
            var material := StandardMaterial3D.new()
            material.albedo_color = Color(0.58, 0.53, 0.46)
            mesh.material_override = material
            body.add_child(mesh)
            var collision := CollisionShape3D.new()
            var shape := BoxShape3D.new()
            shape.size = cube.size
            collision.shape = shape
            body.add_child(collision)
            add_child(body)

func _make_player() -> void:
    player = CharacterBody3D.new()
    player.position = Vector3(0, 1, 0)
    var mesh := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    mesh.mesh = capsule
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.12, 0.30, 0.85)
    mesh.material_override = material
    player.add_child(mesh)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    collision.shape = shape
    player.add_child(collision)
    var camera := Camera3D.new()
    camera.position = Vector3(0, 4, 7)
    camera.rotation_degrees.x = -20
    player.add_child(camera)
    camera.current = true
    add_child(player)

func _make_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var label := Label.new()
    label.text = "ДУШАНБЕ | ПРОТОТИП\nЗадание: исследуйте район"
    label.position = Vector2(20, 20)
    label.add_theme_font_size_override("font_size", 24)
    layer.add_child(label)
    var pad := Control.new()
    pad.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    pad.position = Vector2(20, -180)
    pad.size = Vector2(230, 160)
    layer.add_child(pad)
    _add_move_button(pad, "↑", Vector2(80, 0), "move_forward")
    _add_move_button(pad, "↓", Vector2(80, 105), "move_back")
    _add_move_button(pad, "←", Vector2(0, 52), "move_left")
    _add_move_button(pad, "→", Vector2(160, 52), "move_right")

func _add_move_button(parent: Control, caption: String, pos: Vector2, action: String) -> void:
    var button := Button.new()
    button.text = caption
    button.position = pos
    button.size = Vector2(65, 55)
    button.button_down.connect(func(): Input.action_press(action))
    button.button_up.connect(func(): Input.action_release(action))
    parent.add_child(button)

func _physics_process(delta: float) -> void:
    var direction := Vector3.ZERO
    if Input.is_action_pressed("move_forward"): direction.z -= 1.0
    if Input.is_action_pressed("move_back"): direction.z += 1.0
    if Input.is_action_pressed("move_left"): direction.x -= 1.0
    if Input.is_action_pressed("move_right"): direction.x += 1.0
    direction = direction.normalized()
    player.velocity.x = direction.x * 5.0
    player.velocity.z = direction.z * 5.0
    player.velocity.y -= 18.0 * delta
    if player.is_on_floor() and player.velocity.y < 0.0:
        player.velocity.y = 0.0
    player.move_and_slide()
