extends Node3D

# TAJIKISTAN LIFE — playable vertical-slice foundation.
# The current district is a designed blockout, not claimed to be surveyed Dushanbe.

const WALK_SPEED := 5.2
const RUN_SPEED := 8.0
const GRAVITY := 20.0
const CAR_SPEED := 24.0
const CAR_REVERSE := 10.0
const CAR_STEER := 1.65

var player: CharacterBody3D
var vehicle: CharacterBody3D
var camera: Camera3D
var hud_label: Label
var mode_label: Label
var in_vehicle := false
var car_velocity := 0.0
var district_time := 0.0

func _ready() -> void:
    _build_environment()
    _build_roads()
    _build_city_blocks()
    _build_player()
    _build_vehicle()
    _build_hud()
    _set_camera_target(player)

func _build_environment() -> void:
    var world_env := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.sky.sky_material = ProceduralSkyMaterial.new()
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.66, 0.72, 0.82)
    env.ambient_light_energy = 0.65
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    world_env.environment = env
    add_child(world_env)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 1.25
    sun.shadow_enabled = true
    add_child(sun)

    var ground := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(420, 420)
    ground.mesh = plane
    ground.position.y = -0.12
    ground.material_override = _material(Color(0.30, 0.34, 0.27), 0.95)
    add_child(ground)

func _build_roads() -> void:
    # Temporary street grid to establish scale and navigation while real GIS
    # road geometry is being prepared and attributed.
    for x in [-72.0, -24.0, 24.0, 72.0]:
        _make_road(Vector3(x, 0.015, 0), Vector3(12, 0.04, 300))
    for z in [-72.0, -24.0, 24.0, 72.0]:
        _make_road(Vector3(0, 0.02, z), Vector3(300, 0.04, 12))
    for x in [-72.0, -24.0, 24.0, 72.0]:
        for z in [-72.0, -24.0, 24.0, 72.0]:
            _make_box(Vector3(x, 0.09, z), Vector3(12.4, 0.12, 12.4), Color(0.24, 0.25, 0.25), true)

func _make_road(pos: Vector3, size: Vector3) -> void:
    _make_box(pos, size, Color(0.12, 0.13, 0.14), false)
    var horizontal := size.x > size.z
    var line_size := Vector3(size.x - 1.0, 0.025, 0.18) if horizontal else Vector3(0.18, 0.025, size.z - 1.0)
    _make_box(pos + Vector3(0, 0.035, 0), line_size, Color(0.82, 0.76, 0.48), false)

func _build_city_blocks() -> void:
    var palette := [Color(0.68,0.60,0.49), Color(0.76,0.70,0.58), Color(0.55,0.58,0.56), Color(0.72,0.66,0.59)]
    for x in range(-4, 5):
        for z in range(-4, 5):
            if abs(x) <= 1 and abs(z) <= 1:
                continue
            var seed_value := abs(x * 31 + z * 17)
            var center := Vector3(float(x) * 48.0 + 24.0, 0, float(z) * 48.0 + 24.0)
            var width := 15.0 + float(seed_value % 8)
            var depth := 14.0 + float((seed_value * 3) % 9)
            var floors := 2 + seed_value % 5
            var height := float(floors) * 3.2
            var body := StaticBody3D.new()
            body.position = center + Vector3(0, height * 0.5, 0)
            var mesh := MeshInstance3D.new()
            var cube := BoxMesh.new()
            cube.size = Vector3(width, height, depth)
            mesh.mesh = cube
            mesh.material_override = _material(palette[seed_value % palette.size()], 0.82)
            body.add_child(mesh)
            var collision := CollisionShape3D.new()
            var shape := BoxShape3D.new()
            shape.size = cube.size
            collision.shape = shape
            body.add_child(collision)
            add_child(body)
            _add_windows(center, width, height, depth, seed_value)
            _add_tree(center + Vector3(width * 0.8, 0, depth * 0.65))

func _add_windows(center: Vector3, width: float, height: float, depth: float, seed_value: int) -> void:
    var rows := int(height / 3.2)
    for floor_index in range(rows):
        for col in range(2):
            var pane := MeshInstance3D.new()
            var box := BoxMesh.new()
            box.size = Vector3(1.25, 1.15, 0.10)
            pane.mesh = box
            pane.material_override = _material(Color(0.18, 0.29, 0.36), 0.22, 0.35)
            var side := -1.0 if col == 0 else 1.0
            pane.position = center + Vector3(side * width * 0.24, 1.25 + float(floor_index) * 3.2, -depth * 0.5 - 0.06)
            add_child(pane)

func _add_tree(pos: Vector3) -> void:
    var trunk := MeshInstance3D.new()
    var trunk_mesh := CylinderMesh.new()
    trunk_mesh.top_radius = 0.18
    trunk_mesh.bottom_radius = 0.25
    trunk_mesh.height = 2.2
    trunk.mesh = trunk_mesh
    trunk.position = pos + Vector3(0, 1.1, 0)
    trunk.material_override = _material(Color(0.30, 0.20, 0.12))
    add_child(trunk)
    var crown := MeshInstance3D.new()
    var crown_mesh := SphereMesh.new()
    crown_mesh.radius = 1.35
    crown_mesh.height = 2.6
    crown.mesh = crown_mesh
    crown.position = pos + Vector3(0, 3.0, 0)
    crown.material_override = _material(Color(0.16, 0.32, 0.19), 0.9)
    add_child(crown)

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.position = Vector3(-5, 1.05, 8)
    var body_mesh := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.38
    capsule.height = 1.8
    body_mesh.mesh = capsule
    body_mesh.material_override = _material(Color(0.22, 0.28, 0.34))
    player.add_child(body_mesh)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.38
    shape.height = 1.8
    collision.shape = shape
    player.add_child(collision)
    add_child(player)

func _build_vehicle() -> void:
    vehicle = CharacterBody3D.new()
    vehicle.position = Vector3(5, 0.8, 8)
    var chassis := MeshInstance3D.new()
    var chassis_mesh := BoxMesh.new()
    chassis_mesh.size = Vector3(2.0, 0.75, 4.2)
    chassis.mesh = chassis_mesh
    chassis.material_override = _material(Color(0.12, 0.28, 0.62), 0.25)
    vehicle.add_child(chassis)
    var cabin := MeshInstance3D.new()
    var cabin_mesh := BoxMesh.new()
    cabin_mesh.size = Vector3(1.65, 0.8, 2.0)
    cabin.mesh = cabin_mesh
    cabin.position = Vector3(0, 0.72, -0.25)
    cabin.material_override = _material(Color(0.12, 0.20, 0.25), 0.18, 0.55)
    vehicle.add_child(cabin)
    for side in [-1.0, 1.0]:
        for front in [-1.0, 1.0]:
            var wheel := MeshInstance3D.new()
            var wheel_mesh := CylinderMesh.new()
            wheel_mesh.top_radius = 0.38
            wheel_mesh.bottom_radius = 0.38
            wheel_mesh.height = 0.22
            wheel.mesh = wheel_mesh
            wheel.rotation_degrees.z = 90
            wheel.position = Vector3(side * 1.0, -0.25, front * 1.35)
            wheel.material_override = _material(Color(0.035, 0.035, 0.04))
            vehicle.add_child(wheel)
    var car_collision := CollisionShape3D.new()
    var car_shape := BoxShape3D.new()
    car_shape.size = Vector3(2.0, 1.5, 4.2)
    car_collision.shape = car_shape
    vehicle.add_child(car_collision)
    add_child(vehicle)

func _build_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(18, 18)
    panel.custom_minimum_size = Vector2(310, 82)
    layer.add_child(panel)
    var labels := VBoxContainer.new()
    panel.add_child(labels)
    hud_label = Label.new()
    hud_label.text = "ДУШАНБЕ • ОТКРЫТЫЙ РАЙОН"
    hud_label.add_theme_font_size_override("font_size", 18)
    labels.add_child(hud_label)
    mode_label = Label.new()
    mode_label.text = "Исследуйте район • Найдите автомобиль"
    labels.add_child(mode_label)

    var controls := HBoxContainer.new()
    controls.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    controls.position = Vector2(-300, -112)
    controls.size = Vector2(280, 76)
    layer.add_child(controls)
    _make_control(controls, "◀", "move_left")
    _make_control(controls, "▲", "move_forward")
    _make_control(controls, "▼", "move_back")
    _make_control(controls, "▶", "move_right")

    var action := Button.new()
    action.text = "СЕСТЬ / ВЫЙТИ"
    action.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    action.position = Vector2(-205, -190)
    action.size = Vector2(190, 58)
    action.pressed.connect(_toggle_vehicle)
    layer.add_child(action)

func _make_control(parent: Control, caption: String, action: String) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(64, 68)
    button.button_down.connect(func(): Input.action_press(action))
    button.button_up.connect(func(): Input.action_release(action))
    parent.add_child(button)

func _set_camera_target(target: Node3D) -> void:
    if camera:
        camera.queue_free()
    camera = Camera3D.new()
    camera.position = Vector3(0, 4.8, 8.5)
    camera.rotation_degrees.x = -18
    target.add_child(camera)
    camera.current = true

func _toggle_vehicle() -> void:
    if not in_vehicle and player.global_position.distance_to(vehicle.global_position) < 5.5:
        in_vehicle = true
        player.visible = false
        player.set_physics_process(false)
        _set_camera_target(vehicle)
        mode_label.text = "Автомобиль • WASD / экранные кнопки"
    elif in_vehicle:
        in_vehicle = false
        player.global_position = vehicle.global_position + vehicle.global_transform.basis.x * 2.4
        player.visible = true
        _set_camera_target(player)
        mode_label.text = "Пешком • Исследуйте район"

func _physics_process(delta: float) -> void:
    if in_vehicle:
        _drive_vehicle(delta)
    else:
        _walk_player(delta)

func _walk_player(delta: float) -> void:
    var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var direction := Vector3(input_dir.x, 0, input_dir.y)
    direction = direction.rotated(Vector3.UP, camera.global_rotation.y).normalized()
    var speed := RUN_SPEED if Input.is_key_pressed(KEY_SHIFT) else WALK_SPEED
    player.velocity.x = direction.x * speed
    player.velocity.z = direction.z * speed
    player.velocity.y -= GRAVITY * delta
    if player.is_on_floor() and player.velocity.y < 0:
        player.velocity.y = 0
    if direction.length() > 0.1:
        player.rotation.y = atan2(-direction.x, -direction.z)
    player.move_and_slide()

func _drive_vehicle(delta: float) -> void:
    var throttle := Input.get_action_strength("move_forward") - Input.get_action_strength("move_back")
    var steering := Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
    if throttle > 0:
        car_velocity = move_toward(car_velocity, CAR_SPEED, 12.0 * delta)
    elif throttle < 0:
        car_velocity = move_toward(car_velocity, -CAR_REVERSE, 16.0 * delta)
    else:
        car_velocity = move_toward(car_velocity, 0.0, 5.0 * delta)
    vehicle.rotate_y(-steering * CAR_STEER * delta * clamp(abs(car_velocity) / 8.0, 0.25, 1.0))
    var forward := -vehicle.global_transform.basis.z
    vehicle.velocity = forward * car_velocity
    vehicle.move_and_slide()

func _make_box(pos: Vector3, size: Vector3, color: Color, collision: bool) -> void:
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh.mesh = box
    mesh.material_override = _material(color)
    mesh.position = pos
    add_child(mesh)
    if collision:
        var body := StaticBody3D.new()
        remove_child(mesh)
        body.position = pos
        body.add_child(mesh)
        var col := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = size
        col.shape = shape
        body.add_child(col)
        add_child(body)

func _material(color: Color, roughness: float = 0.8, metallic: float = 0.0) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = roughness
    mat.metallic = metallic
    return mat
