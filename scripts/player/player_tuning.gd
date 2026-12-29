extends Resource
## Perfil de ensaio. Distâncias em px de mundo, tempos em segundos.
@export_group("Deslocamento")
@export_range(40, 240) var walk_speed := 134.0
@export_range(100, 360) var run_speed := 204.0
@export var acceleration := 3000.0
@export var braking := 3600.0
@export var turn_acceleration := 4650.0
@export var air_acceleration := 1650.0
@export var air_braking := 1300.0

@export_group("Salto")
@export_range(0.0, 0.25, 0.005) var coyote_time := 0.10
@export_range(0.0, 0.25, 0.005) var jump_buffer := 0.12
@export_range(0, 2, 1) var corner_pixels := 2

@export_group("Combate")
@export_range(0.0, 0.08, 0.001) var hitstop := 0.045
@export_range(0.0, 3.0, 0.1) var shake_pixels := 1.6
@export var recoil := 175.0
@export var invulnerable_time := 0.64
@export var punch_damage := 12
@export var punch_center := Vector2(16, -25)
@export var punch_size := Vector2(22, 14)
