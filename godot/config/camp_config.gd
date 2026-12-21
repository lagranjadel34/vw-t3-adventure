class_name CampConfig
## Spot de acampada: puzzle de calzos (ui/camp_screen.gd) y pantalla final (ui/camp_end.gd).
## Las piezas y el terreno están en GameConfig.CAMP_* (los usa entities/camp_leveling.gd).

const LAYER := 22

# --- Puzzle de calzos (320x180) ---
const TITLE := "Nivela la furgo"
const HELP := "Toca un calzo y luego una rueda. Toca la rueda para quitarlo."
const LEVEL_OK := "¡Nivelada! Esta noche se duerme bien."
const CAMP := "Acampar"
const RESET := "Quitar todo"
const HINT_AFTER_S := 30.0
const HINT_LOW := "Pista: la %s está más baja. Ponle más calzo."
const HINT_HIGH := "Pista: la %s está más alta. Quítale calzo."
const WHEEL_NAMES := {
	&"fl": "delantera izquierda", &"fr": "delantera derecha",
	&"rl": "trasera izquierda", &"rr": "trasera derecha",
}
const WHEEL_SHORT := {&"fl": "Del. izq.", &"fr": "Del. der.", &"rl": "Tras. izq.", &"rr": "Tras. der."}
const PIECE_TEXT := "%d cm ×%d"
const GROUND_TEXT := "suelo %+d"

const TITLE_Y := 12.0
const TITLE_SIZE := 14
const TEXT_SIZE := 8
const HELP_Y := 26.0
# Furgo vista desde arriba (esquema), con las 4 ruedas como zonas de toque.
const VAN_RECT := Rect2(16, 36, 120, 96)
const VAN_COLOR := Color("2d4e83")
const WHEEL_SIZE := Vector2(52, 34)
const WHEEL_COLOR := Color("272b2e")
const WHEEL_SELECTED := Color("4a3a2a")
const STACK_COLOR := Color("d8742a")
# Niveles de burbuja: de lado (inclinación lateral) y de frente (morro arriba o abajo).
const LEVEL_ROLL_RECT := Rect2(150, 44, 160, 16)
const LEVEL_PITCH_RECT := Rect2(150, 80, 160, 16)
const LEVEL_ROLL_LABEL := "De lado"
const LEVEL_PITCH_LABEL := "De frente"
const LEVEL_TUBE := Color("c9e6b0")
const LEVEL_BUBBLE := Color("f4f9ec")
const LEVEL_MARK := Color("1d2430")
const LEVEL_OK_COLOR := Color("7bc96f")
const BUBBLE_RADIUS := 6.0
const BUBBLE_CM_FULL := 8.0 # con esta inclinación (cm) la burbuja llega al tope
# Bandeja de calzos, abajo.
const TRAY_Y := 140.0
const TRAY_X := 16.0
const TRAY_SLOT := Vector2(52, 26)
const TRAY_GAP := 4.0
const PIECE_COLOR := Color("e0b040")
const BUTTON_COLOR := Color("2a2f38")
const BUTTON_ON := Color("4a3a2a")
const ACTION_RECT := Rect2(240, 140, 72, 26)
const STATUS_Y := 112.0

# --- Pantalla final ---
const END_BG := Color("0d1424")
const END_IMAGE_RECT := Rect2(16, 16, 288, 112) # hueco de la viñeta final (proporción ~2:1)
const END_IMAGE_COLOR := Color("8a9096")
const END_IMAGE_TEXT := "Dibujo pendiente\n(acampada de noche)"
const END_TEXT := "El ruido se ha quedado atrás. Por fin, silencio."
const END_TEXT_NAMED := "%s, el ruido se ha quedado atrás. Por fin, silencio."
const END_TEXT_Y := 140.0
const END_FIN := "FIN"
const END_FIN_SIZE := 28
const END_FIN_DELAY_S := 2.5
const END_FADE_S := 1.0
const END_BACK := "Volver al menú"
const END_BACK_RECT := Rect2(110, 150, 100, 24)
