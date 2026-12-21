# Furgonetas (Elegir camperizador)

Fuente de verdad: `godot/config/vehicle_config.gd` (la primera de la lista es la de por defecto). Fichas originales de la dirección en `docs/arte/fichas/`.

Nombres visibles (decidido el 2026-12-18): «Furgoneta azul» y «Furgoneta marrón», sin marcas reales. Los ids internos (`t3_*`), las carpetas de sprites (`dehler/`, `carthago/`) y los nombres de archivo de las fichas no cambian.

| | Furgoneta azul (por defecto) | Furgoneta marrón |
|---|---|---|
| id | `t3_dehler_profi` | `t3_carthago` |
| Año | 1985 | 1983 |
| Motor | 1.9 gasolina, 90 CV | 1.6 diésel, 78 CV |
| Techo | Fibra, con escotilla | Blanco, redondeado |
| Aspecto (G12) | gris azulado, faros redondos, llantas de chapa | ocre, llantas de aleación, antinieblas |
| Medidas | 4,57 × 1,84 m, alto 2,34 m, batalla 2,46 m | igual |
| Carga | `camper` (300 kg, `GameConfig.VAN_LOAD_PRESETS_KG`) | igual |

Llantas (decidido el 2026-12-18): de serie, TODAS las furgos llevan la llanta n0 (acero con tapacubos liso, `canon/llanta.png` = `ficha-llantas-n0-v2.png`, ver `docs/ARTE.md`). Las demás llantas son mejoras del taller (n1 = all-terrain…). Los sprites de la v1 conservan las llantas de la tabla (chapa / aleación): no se aprecian en la partida. La llanta n0 se aplicará en la v2 (furgo en 3D).

Piezas de serie (decidido el 2026-12-18): todas las furgos empiezan con piezas de serie. La línea «Llantas de aleación» se quitó de la ficha de la furgoneta marrón (ahora dice «Faros antiniebla»); las llantas de aleación quedan para la v2 como mejora. La tercera furgo (la syncro) no se hace hasta tener afinadas las fichas de estas dos.

Comunes: caja de 4 marchas, tope 100 km/h (`GameConfig.VAN_TOP_SPEED_KMH`); peso = `VAN_EMPTY_MASS_KG` + carga.

## Sprites
- En el mapa: vista superior en HD por estado de daño (`tools/sprites/top_hd.py` → `godot/assets/sprites/<furgo>/top_d*.png`).
- Escaparate del menú: 24 rumbos con ruedas rodando (`tools/sprites/export_garage.py` → `garage.png`).
- Ficha técnica: vistas laterales recortadas de la ficha de la dirección (`godot/assets/vehicles/`).
- Estados de daño 0-3 (motor): limpia → óxido → abolladuras, luna rajada, faro roto → óxido grande, puerta de imprimación; el humo pasa de gris claro a negro.

La propuesta isométrica de 16 direcciones (T3 Westfalia, oct-22) quedó superada por la vista superior HD (G15).
