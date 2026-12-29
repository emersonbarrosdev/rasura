extends RefCounted
## Mapa único do skatista, compartilhado entre salas e campanha.
const BINDINGS := {
    &"up": [KEY_W, KEY_UP, JOY_BUTTON_DPAD_UP],
    &"down": [KEY_S, KEY_DOWN, JOY_BUTTON_DPAD_DOWN],
    &"punch": [KEY_J, JOY_BUTTON_X],
    &"kick": [KEY_L, JOY_BUTTON_Y],
    &"special": [KEY_C, JOY_BUTTON_LEFT_SHOULDER],
    &"ride": [KEY_F, JOY_BUTTON_LEFT_STICK],
    &"cycle": [KEY_Q, JOY_BUTTON_RIGHT_STICK],
    &"equip_skate": [KEY_1], &"equip_yoyo": [KEY_2], &"equip_bat": [KEY_3]
}

static func install() -> void:
    for action: StringName in BINDINGS:
        if InputMap.has_action(action):
            continue
        InputMap.add_action(action)
        for key: int in BINDINGS[action]:
            if key < 32:
                var pad := InputEventJoypadButton.new()
                pad.button_index = key as JoyButton
                InputMap.action_add_event(action, pad)
            else:
                var keyboard := InputEventKey.new()
                keyboard.keycode = key as Key
                InputMap.action_add_event(action, keyboard)
