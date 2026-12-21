# Hitos

Hito = entregable pequeño, probable y cerrado. Un prompt, una prueba, un commit.

## Phaser (congelado el 2026-10-22)

Los pendientes se rehacen en Godot: 4 → G2 (intro), 6 → G10/G11 (tráfico y peatones), 7 → G9/G14/G17 (salida, carretera y bosque), 10 → G8 (sonido) y controles táctiles de G1, 11 → APK en Releases (G1) en vez de PWA/Capacitor. Siguen abiertos: 8 (spot de acampada; hay un modelo de calzos en `godot/entities/camp_leveling.gd`, sin hito cerrado) y 9 (final).

- [x] 1. Proyecto base: Phaser + Vite arrancando (pantalla negra 320x180).
- [x] 2. Furgoneta controlable (sprite T3 de la dirección): aceleración, giro, inercia.
- [x] 3. Pantalla de menú/título: fondo (arte de la dirección) + Empezar/Elegir VW/Configuración.
- [ ] 4. Intro: presentación de la historia (ciudad caótica -> salir en la VW T3 -> bosque).
- [x] 5. Mapa Tiled: ciudad con calles y colisiones (Sevilla esquemática: río, Triana, casco, Catedral, Maestranza, María Luisa, Plaza de España, salida A-4; regenerar con `npm run map`).
- [ ] 6. Caos urbano: coches IA, peatones, obstáculos.
- [ ] 7. Salida de la ciudad -> carretera -> bosque.
- [ ] 8. Spot de acampada: zona trigger para aparcar.
- [ ] 9. Final: acampada nocturna + "FIN".
- [ ] 10. Pulido: audio, controles táctiles (base táctil hecha: joystick, menú e intro por toque, layout móvil).
- [ ] 11. PWA en Vercel y APK con Capacitor.

## Godot (desde 2026-10-22)

Migración por paridad: Phaser queda como referencia. Hitos con prefijo G.

- [x] G1. Proyecto Godot: T3 conduciendo por Sevilla (modelo bicicleta portado), cámara con zoom, joystick y pedales, APK automático en Releases.
- [x] G2. Menú de inicio (hoguera, estrellas fugaces) e intro con viñetas, portados de Phaser. Menú: Empezar, Elegir camperizador, Configuración y Salir; Configuración tiene Créditos; el botón "atrás" de Android vuelve al menú (y desde el menú sale del juego).
- [x] G3. HUD: cuentakilómetros de rodillos (arriba a la derecha, pegado al borde aunque la pantalla sea más ancha).
- [x] G4. Caja de cambios de 4 marchas (rejilla T3: 1ª abajo-izq, 2ª arriba-izq, 3ª abajo-der, 4ª arriba-der; palanca encima de los pedales): automática por defecto, manual deslizando la palanca o con Q/E.
- [x] G5. Derrape y agarre: la cola se va en curvas rápidas y con freno de mano (Espacio), peso según camperización, tope 100 km/h.
- [x] G6. Sprite isométrico de la T3 Dehler (prueba): 24 rumbos, ruedas girando y con volante, faros (L), daño 0-3 (K) y humo según daño. Hojas generadas con `tools/sprites/export_godot.py` desde un modelo 3D low-poly. Desde la 0.1.29+ las hojas (T3 y coches) se generan con la cámara cenital en perspectiva del mapa (`CAM_HEIGHT_PX` en `tools/sprites/t3gen.py` = `CITY_CAMERA_HEIGHT`).
- [x] G7. Mapa en perspectiva estilo GTA 1: cámara cenital con perspectiva (`CITY_CAMERA_HEIGHT`), los edificios se abren desde el centro de la pantalla, fachadas con ventanas, sombras en el suelo. Alturas por tipo (casas de 3 plantas, pisos en Nervión, Giralda, Torre Sevilla). Monumentos: Giralda, Catedral, Torre del Oro, Reales Alcázares, Archivo de Indias, Las Setas, Torre Sevilla, Maestranza y Plaza de España con sus torres. Volumen y colores como propiedades de los tiles en Tiled (`npm run map`).
- [x] G8. Sonido (sintetizado, provisional): motor bóxer que sigue las vueltas, clac de palanca según la holgura de la caja (de serie gastada; el taller la arreglará), ambiente de ciudad (tráfico y bocinas) que se apaga hacia la salida A-4 y deja paso a pájaros, y Configuración > Sonido (volumen y silencio, se guarda).
- [x] G9. Mapa del bosque (`scripts/gen-bosque-map.mjs`, `npm run map:bosque`): por la salida A-4 de Sevilla se entra a la extensión (A-4 entre olivares → carretera comarcal → camino de tierra → pinar → claro con laguna y spot de acampada); volviendo al borde oeste se regresa a Sevilla. Fundido corto y misma velocidad al cambiar de mapa. Ambiente de campo en todo el bosque. La T3 sale al pie del Puente de Triana, en la orilla del Arenal.
- [x] G10. Vida en la calle y puente de Triana: 10 coches en 4 circuitos (Triana–San Telmo, Triana–Remedios y Nervión) que frenan ante la furgo y en rojo; semáforos que cambian por ejes; naranjos en las aceras; peatones que se apartan de la furgo. Puente de Triana recto con barandillas de hierro, farolas, aceras, arcos con anillos bajo la calzada (`StreetProps`), Capillita del Carmen y Altozano. La T3 sale en la cabeza del puente, lado Paseo de Colón. Prueba: `tests/traffic_test.gd`.
- [x] G11. Peatones a escala de la T3: figuras de pie con la misma vista oblicua (16 px de alto), y si la furgo los atropella quedan tendidos en el suelo con un charco de sangre. Prueba: `tests/pedestrian_test.gd`.
- [x] G12. Elegir camperizador: pantalla del menú con escaparate girando (24 rumbos, ruedas rodando) y la furgo elegida se guarda. Icono "i" (o tecla F) que abre la ficha técnica: vista lateral de la ficha de la dirección y datos (año, medidas, techo, motor, caja, peso, velocidad). Dos T3 de techo alto según las fichas de la dirección: Dehler Profi 1983 (por defecto: gris azulado, techo de fibra con escotilla, faros redondos, llantas de chapa) y Carthago 1982 (ocre, techo blanco redondeado, llantas de aleación, antinieblas). Lista en `config/vehicle_config.gd`; hojas con `python3 tools/sprites/export_godot.py` (una carpeta por furgo).
- [x] G13. Taller Karvans: nave en el polígono junto a la A-4 (Nervión), carril desde la autovía y portón abierto; al entrar la furgo se pausa el juego y sale el menú del taller (provisional, `godot/ui/workshop_menu.gd`). Zonas de tipo `taller` en Tiled + `<nombre>_salida`.
- [x] G14. Acceso al bosque por carretera convencional: la salida de Sevilla (Nervión) y el bosque se unen con una carretera de dos carriles de 2 tiles, arcén y línea central discontinua (marcas viales como objetos `linea` de Tiled, `godot/scripts/road_markings.gd`), en vez de la autovía de 6 tiles. Entra recta desde la ciudad y serpentea hasta el cruce con la pista forestal. Prueba: `tests/road_test.gd`.
- [x] G15. T3 en HD y pasos de peatones: la furgo usa la vista superior de la ficha de la dirección a 4x (`tools/sprites/top_hd.py`) y gira sin escalones con filtro lineal y mipmaps, con su sombra. Pasos de cebra con línea de detención y semáforo en los cruces (todos los de las rutas y alguno suelto), objetos `paso` de Tiled; los coches que llegan paran en rojo (en ámbar si les da) y ceden a quien cruza; los peatones cruzan al principio de su verde y si no esperan en el bordillo. Prueba: `tests/crossing_test.gd`.
- [x] G16. Alta resolución: stretch `canvas_items` (lógica en 320x180, dibujo a la resolución de la pantalla). Tiles pixelados; la T3 en HD, los polígonos y los textos salen nítidos. Líneas con `GameConfig.LINE_WIDTH` y rótulos del mapa con Fredoka.
- [x] G17. Circunvalación: la carretera comarcal no acaba en el bosque; rodea el pinar y vuelve a Sevilla por una segunda salida (sur). Dentro del circuito, una desviación de tierra abandona el asfalto hacia el claro y el spot. Sevilla tiene dos puertas (`salida_a4`, `salida_sur`). Mapas separados con fundido, no un mapa gigante. Prueba: `tests/road_test.gd`.
- [x] G18. Rosa de los vientos arriba a la izquierda (`godot/ui/compass.gd`): Norte arriba en rojo, N/E/S/O, y un punto parpadeante que es la furgo, colocado en la rosa según su sitio en el mapa (el rectángulo del mapa encaja dentro del círculo). Prueba: `tests/compass_test.gd`.
- [x] G19. Taller Karvans: al llegar al portón sale "¿Entrar en el taller?" (hueco de la foto de Karvan's pendiente); "Seguir de largo" no vuelve a preguntar hasta salir del portón. Dentro, mejoras gratis de momento: neumáticos all terrain, distribución + filtro + aceite y swap motor TDi; se guardan en Ajustes (`godot/config/workshop_config.gd`). Pendiente: sus efectos en la conducción y el dinero. Pruebas: `tests/workshop_test.gd`, `tests/workshop_decline_test.gd`.
- [x] G20. Pantalla de paso al campo: al salir de Sevilla hacia el bosque (A-4 o salida sur) se pausa el juego y sale la carretera de montaña al atardecer (imagen de la dirección) con la furgo alejándose en perspectiva hasta perderse tras la curva. Sonido: silencio de montaña (viento y pájaros), el motor arranca y se apaga con la distancia; onomatopeyas del motor ("BRRRUM!") que se encogen al alejarse y "pío pío" en el monte. SALTAR (o Esc) la corta. Fondo y furgo recortada con `python3 tools/sprites/transition_road.py`; ajustes en `godot/config/transition_config.gd`. Prueba: `tests/transition_test.gd`.
- [x] G21. Escribe tu nombre: al pulsar Empezar sale una pantalla para escribir el nombre del personaje (no tiene nombre fijo) antes de la intro; se guarda en Ajustes (`Settings.player_name`) para usarlo en toda la partida. Sin nombre no deja seguir. Prueba: `tests/name_entry_test.gd`.
- [x] G22. Paso al campo mejorado y objetivo inicial: la cámara arranca a ras de asfalto y se eleva; la furgo humea, lleva los pilotos encendidos, entra en la curva girando (se le ve el costado) y se pierde tras el rasante en vez de desvanecerse; al acabar, la imagen se funde y deja ver el bosque. Al empezar la partida, un recuadro con el objetivo ("Sal de la ciudad y busca un spot donde pasar la noche", con el nombre del jugador) que se cierra al tocar o solo. Pruebas: `tests/transition_test.gd`, `tests/objective_test.gd`.

## v1.0 «Pernocta: A Camper Adventure» (desde 2026-12-18)

- [ ] V1. Fase 1: nombre del juego (título PERNOCTA y subtítulo «A Camper Adventure»; furgos sin marca), créditos a nombre de 34GameStudio y validación del guardado al cargar (silencio, nombre y mejoras).
- [ ] En el taller, opción «Ver en Google Maps» que abre la ficha real de Karvans (OS.shell_open). Requisito antes de publicar: permiso por escrito de Karvans. Programada en la fase 2 (`GameConfig.WORKSHOP_MAPS_URLS`, `ui/workshop_menu.gd`), sin probar.
- [ ] V2. Fase 2 (rama `fase2-jugabilidad`, sin probar: Godot no está en el equipo; falta el APK):
  - Objetivos encadenados en `entities/trip.gd`: «Sal de la ciudad» → al llegar al bosque «Sigue la carretera» → a los `BREAKDOWN_AFTER_KM` (0,4 km, en la escala del juego) avería → «Busca un taller: Karvans» → al salir del taller arreglada «Busca un spot» → en `spot_acampada`, panel provisional del final y vuelta al menú.
  - Averías en `entities/van.gd` (datos en `GameConfig.BREAKDOWNS`, una al azar): pinchazo (tira hacia la derecha, tope al 45 %) y motor (humo negro, tirones cada 2,4 s, tope al 55 %). Forzarla (gas a fondo en el tope 6 s) sube el daño un nivel; al máximo se para y solo queda la grúa.
  - Paneles provisionales (`ui/story_panel.gd`, con hueco de viñeta): pinchazo → «Cambiar la rueda» (de momento la cambia sin puzzle; con la de repuesto el objetivo sigue siendo Karvans) o «Llamar a la grúa»; motor → «Seguir hasta el taller» o grúa. La grúa lleva a la puerta de Karvans y abre el taller. Karvans arregla avería y chapa.
  - Tests nuevos: `tests/trip_test.gd`, `tests/breakdown_drive_test.gd`, `tests/breakdown_tow_test.gd` (sin ejecutar).
- Todas las furgos empiezan con piezas de serie (llanta n0). La tercera furgo (syncro) espera a tener afinadas las fichas de las otras dos.

Flujo de objetivos v1.0 (decidido por la dirección el 2026-12-18):
1. Empieza en mitad de la ciudad. Objetivo: salir de la ciudad.
2. A los pocos km, avería. El objetivo cambia a: buscar taller.
3. Al llegar a Karvans, mejoras en el taller (por diseñar). Se instalan en la furgo.
4. Vuelve el objetivo principal: buscar el spot para acampar.

Taller Karvans es el único taller del juego por ahora: con una avería, en cualquier parte del mapa, hay que llegar a él sí o sí. Futuro: según la gravedad, elegir entre grúa o llegar por tus medios. Pendiente: cómo penalizar sin dinero.

Pendientes v1.0:
- [ ] Objetivos encadenados (salir → avería → taller → spot).
- [ ] Avería a los pocos km (hoy solo hay daño de prueba con la tecla K). Dos averías de momento:
  - Pinchazo: en el mapa no se ve; solo se nota en la conducción (la furgo tira hacia un lado). Al pinchar se abre una pequeña escena animada (estilo viñetas de la intro o `ui/map_transition.gd`) que pone en contexto y enseña la rueda pinchada. Opciones: cambiarla uno mismo (puzzle de cambio de rueda) o llamar a la grúa (lleva a Karvans).
  - Motor: humo negro y tirones; obliga a ir a Karvans. Sprite: humo negro (además de los estados de daño que ya hay).
  - Penalización sin dinero: modo cojo (menos potencia y velocidad punta) y la avería empeora si se fuerza.
- [ ] Arte de averías: pantalla del pinchazo con la rueda pinchada (director artístico) y humo negro del motor en el sprite (furgoneta azul y marrón).
- [ ] Puzzle de cambio de rueda (diseño aprobado por la dirección el 2026-12-18): minijuego de 3 pruebas, unos 45 s, con una animación corta entre pruebas y «Llamar a la grúa» siempre disponible:
  1. Bombear el gato tocando a ritmo: lento no sube; muy rápido se tambalea.
  2. Aflojar 5 tuercas: una aguja oscila sobre una barra de fuerza; hay que tocar en la zona verde.
  3. Apretar en estrella: se muestra el orden de las 5 tuercas y se repite de memoria (tipo Simón); si fallas, se vuelve a mostrar.
- [ ] Fichas de objetos y mejoras: cada cosa que se adquiere tiene su ficha, como las de las furgos. Primera: «Neumáticos all terrain», con la pila de neumáticos en pixel art (borrador `tools/sprites/neumaticos_pila.py`, 68x84 px, pendiente de aprobar). Plantilla propuesta (sin implementar):
  - Misma tarjeta que la ficha de la furgo (constantes `SHEET_*` de `config/menu_config.gd`): margen de 8 px, 304x164 en la pantalla de 320x180 y fondo claro.
  - Arriba, el nombre (título). A la izquierda (x 14-150, y 34-146), la imagen a tamaño 1:1, centrada. A la derecha (desde x 160), los datos en filas.
  - Campos: nombre, descripción corta (2-3 líneas, unos 60 caracteres), efecto en la conducción (filas tipo «Agarre en tierra: +», «Velocidad punta: =»), estado (gratis / instalado).
  - Botones abajo: «Instalar» (o «Instalado», desactivado) y «Cerrar».
  - En el menú del taller (`ui/workshop_menu.gd`), elegir una mejora abre su ficha en vez de instalarla directamente; se instala desde la ficha.
  - Datos en `WorkshopConfig.UPGRADES`, con campos nuevos: `imagen`, `descripcion` y `efectos`.
- [ ] Diseño de las mejoras del taller y su efecto en la furgo (hoy se guardan, pero no cambian nada).
- [ ] Terminar las pantallas de la intro (las viñetas 4 y 5 siguen con rectángulos de prueba).
- [ ] Pantallas y gráficos del puzzle de calzos (la lógica existe en `entities/camp_leveling.gd`, sin pantalla). Diseño aprobado (2026-12-18): puzzle de burbuja con vista lateral y nivel de burbuja (de lado y de frente); se arrastran calzos de 4, 7, 10 y 13 cm, uno por rueda; pista a los 30 s; nivelada → pantalla final → FIN.
- [ ] Pantalla final de la acampada, distinta de la portada del menú.
