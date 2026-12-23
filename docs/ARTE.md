# Arte

- Arte original de la dirección (fichas, fondos, imágenes de menú y transiciones). Lo que no exista se deja en placeholder (rectángulos): no se inventan sprites.
- Assets del juego en `godot/assets/` (`sprites/`, `vehicles/`, `backgrounds/`, `maps/`, `fonts/`, `icon/`).
- Sprites de furgos y coches generados desde modelos 3D low-poly y fichas de la dirección con los scripts de `tools/sprites/` (`top_hd.py`, `export_godot.py`, `export_garage.py`, `transition_road.py`...).
- Referencias originales en `docs/arte/`:
  - `fichas/`: fichas de la dirección de las furgos (furgoneta azul: `dehler-profi-*`; furgoneta marrón: `carthago*`) y niveladores/calzos.
  - `campamento_nocturno_v1.jpg`: fondo del menú.
## Guía de estilo (borrador, pendiente de aprobar)

Sacada solo de la versión más actual de cada ficha de `docs/arte/fichas/`: furgos `dehler-profi-v2-azul.jpg` y `carthago-v2-lado-derecho.jpg`; objetos `niveladores-calzos.jpg`. También de los sprites que salen de ellas (`godot/assets/vehicles/`, `godot/assets/sprites/`). Muestra de la paleta: `referencias/vw-t3-adventure/borradores/paleta.png` del estudio.

### Paleta cerrada (33 colores)
Cada material lleva 3 tonos (sombra · base · luz), y a veces un brillo puntual.
- Carrocería furgoneta azul: `#121b2c` `#1d2f5d` `#2d4e83` · franja `#5b7e8e` `#9cbdd3`
- Carrocería furgoneta marrón: `#7e522a` `#976435` `#b27f4c` · franja burdeos `#41121d` · azul del dibujo lateral `#1d80bb`
- Blanco (techos, cabinas): `#c9ced2` `#e3e3e3` `#fdfdfc`
- Metal, llanta y plástico gris (calzos): `#5c5d69` `#74767e` `#a7b0b6` `#d0d6d9` · óxido `#845932`
- Goma, negros y contorno: `#131315` `#272b2e` `#333635` `#5d5f63`
- Cristal: `#33464c` `#8ea5a6` `#a8cad2`
- Luces: intermitente `#dc8c19`, antiniebla `#a28f12`, piloto rojo `#a83a2e`
- Fondos: ficha de furgo `#b8d6d1` `#c4d2d3`, ficha de objeto `#e0e1dc`, tarjeta del juego `#d9e3e5`, UI oscura `#2a2f38`

Hecho: los colores salen de las muestras que traen las propias fichas v2 (columna de cuadrados a la izquierda) y de los colores medidos en carrocería, ruedas, cristales, luces y calzos. Hipótesis: el rojo del piloto (`#a83a2e`), los tonos claros del metal y el óxido están estimados (no hay una muestra clara en las fichas).

### Rasgos
- Contorno: 1 píxel de juego, casi negro (`#131315`), nunca negro puro. Los objetos (calzos) llevan el mismo contorno y fondo claro liso. Las líneas interiores (puertas, juntas) van en el tono de sombra del material.
- Luz: cenital y suave. Arriba más claro (techo, hombros) y abajo más oscuro. Sin sombras proyectadas largas.
- Tonos: 3 por material y 1 brillo como mucho. Los planos son de color, sin degradados.
- Tramado (dithering): solo en fondos (la trama de puntos de las fichas), nunca en los objetos.
- Antialias: no. Bordes duros de píxel. Las fichas vienen de IA con suavizado JPEG; al ajustarlas se cuantiza a la paleta y se limpian los bordes.
- Escala: 1 píxel de juego ≈ 4 píxeles de las fichas (la furgo lateral mide unos 590 px en la ficha y 140 px en el juego).

### Tamaños por tipo (en píxeles del juego, pantalla 320x180)
- Imagen de ficha (columna izquierda): hasta 136x112. Furgo lateral: 140x76 (ya existe). Objeto de ficha: unos 64-96 px de alto (pila de neumáticos: 68x84).
- Viñeta de escena (intro, pinchazo, grúa): pantalla completa 320x180, o 160x90 si va dentro de un recuadro.
- Objeto suelto en el mapa: de 16 a 32 px (tiles de 16x16).
- Sprite cenital de furgo: unos 64 px de largo en juego. El archivo HD se guarda a 4x (p. ej. `top_d0.png`, 260x129).

### Método de trabajo
1. La dirección genera la imagen con su herramienta de IA a partir de la foto, con el texto guía de abajo.
2. El agente la ajusta: tamaño exacto del tipo, cuantizar a la paleta cerrada, quitar el fondo (transparente), contorno de 1 px y revisión x4. Si falta información, se toma de la referencia canónica.
3. Borrador en `referencias/vw-t3-adventure/borradores/`. Solo tras la aprobación pasa a `godot/assets/` y se hace commit.
4. Nada de dibujar sprites «a mano» por código salvo formas simples (placeholders).

### Nombres de las fichas
- Forma: `ficha-<objeto>-n<nivel>[-v<versión>].png`, en minúsculas, sin espacios ni tildes y con guion (como las fichas que ya hay, p. ej. `dehler-profi-v2-azul.jpg`).
- `n` es el nivel de mejora: `n0` es lo de serie, `n1` la primera mejora, `n2` la siguiente…
- `v` es la versión del dibujo, solo si se rehace la misma ficha (sin `v` = primera versión).
- Ejemplos: `ficha-llantas-n0.png` (llantas de serie), `ficha-llantas-n1.png` (all-terrain), `ficha-llantas-n1-v2.png` (segundo dibujo de la all-terrain).
- Si un archivo de gráficos o fichas no cumple la regla de nombres por un error al nombrarlo, el agente lo renombra sin pedir permiso y lo comunica después. Solo renombrar: nunca borrar ni sobrescribir (si el nombre destino ya existe, preguntar).

## Sistema de fichas (decidido por la dirección el 2026-12-19)

Hay dos tipos de ficha, con reglas distintas.

### 1. Ficha de FURGONETA (hoja de modelo, base del 3D de la parte 2)
Cada furgo tiene **3 archivos**:
1. `ficha-furgoneta-<color>-<año>-laterales[-vN]`: lateral izquierdo y lateral derecho.
2. `ficha-furgoneta-<color>-<año>-frontal-trasera[-vN]`: frontal y trasera.
3. `ficha-furgoneta-<color>-<año>-34-superior[-vN]`: 3/4 delantera (la recomendada para modelar en 3D) y vista superior (cenital). La 3/4 trasera es opcional.

Ejemplo: `ficha-furgoneta-azul-1985-34-superior-v1.png`.

Contenido de la ficha:
- Nombre del juego y año (por ejemplo «Furgoneta azul · 1985»). Sin marcas ni logos.
- Piezas de serie (n0), cada una con su ficha de mejora (por ejemplo la llanta `ficha-llantas-n0`).
- Colores con su código hex (muestras a un lado).
- Proporciones y medidas aproximadas (largo, ancho, alto, batalla; ver `docs/VEHICULOS.md`).
- Detalles: techo, ventanas, claraboyas, toldo, escalera, franjas…
- Qué se ve en el sprite 2D de la v1 (vista superior y laterales de la ficha técnica) y qué queda solo para el 3D.

Regla de coherencia entre los 3 archivos:
- **Misma escala**: la furgo mide los mismos píxeles de alto en todas las vistas, apoyada en una misma línea de suelo.
- **Mismo fondo neutro** en los 3 (sin tramado detrás de la furgo).
- **Mismos colores hex** en todas las vistas.
- El **ancho** del frontal y de la trasera es igual al ancho que se ve en la vista superior.
- El **largo** de los laterales es igual al largo de la vista superior.

### 2. Ficha de MEJORA mecánica (u objeto)
- Nombre: `ficha-<objeto>-n<nivel>[-v<versión>]` (regla de arriba).
- Contenido:
  - Nombre visible y nivel (`n0` de serie, `n1`, `n2`…).
  - Imagen pixel art del objeto solo, sin fondo o con fondo neutro, con **una única vista**, siempre la misma para todas las mejoras de su tipo (llantas: la rueda de frente, que es la que recorta el taller).
  - Efecto real en el juego, con el número de `godot/config/workshop_config.gd` (hoy: all-terrain «agarre en tierra +25 %», juego de calzos completo «+1 pieza de cada altura»).
  - En qué furgos se puede montar.
  - De qué ficha o referencia canónica sale (por ejemplo `canon/llanta.png`).

### Carpetas (propuesta, sin mover nada hasta el «sí» de la dirección)
- `docs/arte/fichas/furgonetas/`: fichas de furgoneta.
- `docs/arte/fichas/mejoras/`: fichas de mejoras y objetos.

### Fichas que hay hoy (2026-12-19)
| Archivo | Dónde | Tipo | Vistas | Notas |
|---|---|---|---|---|
| `dehler-profi-v2-azul.jpg` | `docs/arte/fichas/` | Furgoneta (azul) | lateral izq., lateral der., frontal, trasera, superior (5) | Lleva «VW T3 Dehler Profi», logos y matrícula: hay que limpiarlos. Le falta la 3/4. |
| `carthago-v2-lado-derecho.jpg` | `docs/arte/fichas/` | Furgoneta (marrón) | lateral izq., lateral der., frontal, trasera, superior (5) | Lleva «VW T3 Carthago», logos, matrícula y un dibujo en la puerta. Le falta la 3/4. |
| `carthago.jpg` | `docs/arte/fichas/` | Furgoneta (marrón, v1) | lateral izq., 3/4 delantera der., trasera, superior (4) | Versión anterior. |
| `ficha-furgoneta-azul-1985-v2.jpeg` | `referencias/vw-t3-adventure/` | Furgoneta (azul) | 3/4 delantera izq. (1) | Logo VW en la calandra; llantas de aleación (la de serie es la n0). Encaja en el archivo «34-superior», al que le falta la vista superior. |
| `ficha-llantas-n0-v2.png` | `docs/arte/fichas/` y `referencias/` | Mejora n0 | pila de lado + rueda de frente | Llanta de serie (canónica). |
| `ficha-llantas-n1.png` | `docs/arte/fichas/` y `referencias/` | Mejora n1 | pila de lado + rueda de frente | All-terrain. |
| `niveladores-calzos.jpg` | `docs/arte/fichas/` | Objeto | lateral, frontal (x2), trasera | Lleva el texto «LEVEL UP» en las piezas: comprobar que no sea una marca. Nombre propuesto: `ficha-calzos-n0`. |

### Encargos para Gemini: furgoneta azul 1985
Tres encargos, uno por archivo, **en la misma conversación de Gemini** y en este orden (el 2 y el 3 se apoyan en el resultado del 1). Se guardan en `referencias/vw-t3-adventure/borradores/` con su nombre y, aprobados, pasan a `docs/arte/fichas/`.

Datos comunes (medidos en `dehler-profi-v2-azul.jpg`):
- Colores de la carrocería: azul `#345286`, franja y techo claro `#98bdc6`, gris azulado `#65838e`, sombra `#1c2a37`. Fondo de la hoja `#bad5ce`.
- Correcciones respecto a esa ficha: sin título «VW T3 Dehler Profi» ni ningún texto de marca; sin logos VW delante ni detrás; llantas de serie n0 (acero con tapacubos liso, como `canon/llanta.png`), no de aleación; matrícula en blanco, sin letras.
- Regla de coherencia: misma escala y misma línea de suelo en todas las vistas; mismo fondo liso; mismos colores; el ancho del frontal y la trasera = ancho de la vista superior; el largo de los laterales = largo de la vista superior.

**1. `ficha-furgoneta-azul-1985-laterales`**
Adjuntar: `docs/arte/fichas/dehler-profi-v2-azul.jpg` (modelo) y `referencias/vw-t3-adventure/canon/llanta.png` (llanta).
> Hoja de modelo en pixel art retro de 16 bits de la furgoneta de la primera imagen adjunta, con dos vistas una al lado de la otra: lateral izquierdo a la izquierda y lateral derecho a la derecha, las dos a la misma escala y apoyadas en la misma línea de suelo. Fondo liso de color #bad5ce, sin tramado. Mismos colores que la imagen: carrocería azul #345286, franja y techo claro #98bdc6, gris azulado #65838e y sombras #1c2a37. Contorno oscuro de 1 píxel, 3 tonos por material, sin degradados ni antialias. Cambios obligatorios: las cuatro ruedas con la llanta de acero con tapacubos liso de la segunda imagen adjunta (nada de llantas de aleación); sin ningún logotipo ni marca; sin título ni texto, salvo «LATERAL IZQUIERDO» y «LATERAL DERECHO» debajo de cada vista y «Furgoneta azul · 1985» arriba. Mantén las proporciones, las ventanas, el techo alto y los detalles del original.

**2. `ficha-furgoneta-azul-1985-frontal-trasera`**
Adjuntar: `dehler-profi-v2-azul.jpg`, `canon/llanta.png` y el resultado aprobado del encargo 1.
> Con el mismo estilo, la misma escala, la misma línea de suelo y los mismos colores que la hoja de laterales que acabamos de hacer (tercera imagen adjunta), dibuja la misma furgoneta en pixel art de 16 bits con dos vistas: frontal a la izquierda y trasera a la derecha, a la misma altura que en los laterales. Fondo liso #bad5ce. Cambios obligatorios: sin el logotipo del frontal ni el de la trasera (deja la calandra y el portón lisos); matrícula delantera y trasera en blanco, sin letras ni números; llantas de acero con tapacubos liso como en la segunda imagen. Texto solo «FRONTAL» y «TRASERA» debajo de cada vista y «Furgoneta azul · 1985» arriba.

**3. `ficha-furgoneta-azul-1985-34-superior`**
Adjuntar: el resultado aprobado del encargo 1, el del 2, `dehler-profi-v2-azul.jpg` (vista superior) y `canon/llanta.png`. Opcional: `referencias/vw-t3-adventure/ficha-furgoneta-azul-1985-v2.jpeg` como idea de encuadre de la 3/4.
> Con el mismo estilo, escala y colores que las dos hojas anteriores, dibuja la misma furgoneta en pixel art de 16 bits con dos vistas: a la izquierda, en perspectiva 3/4 desde delante y el lado izquierdo, un poco desde arriba; a la derecha, vista superior cenital, con el morro hacia la derecha. El largo de la vista superior tiene que ser igual al de los laterales y su ancho igual al del frontal. Fondo liso #bad5ce. Cambios obligatorios: sin logotipos ni marcas, matrícula en blanco y llantas de acero con tapacubos liso como en la imagen de la llanta. Texto solo «3/4 DELANTERA» y «SUPERIOR» debajo de cada vista y «Furgoneta azul · 1985» arriba.

**4. `ficha-furgoneta-azul-1985-giro16` (8 ángulos que faltan para un giro de 16)**
El giro de la selección usa hoy 8 vistas (cada 45°). Para 16 (cada 22,5°) faltan 8 vistas intermedias. Ángulo = cuánto ha girado la furgo: 0° de frente a cámara, 90° de perfil con el morro hacia la derecha de la imagen, 180° de espaldas, 270° de perfil con el morro hacia la izquierda.
Adjuntar: `referencias/vw-t3-adventure/ficha-furgoneta-azul-1985-v2.jpeg` (escala, frontal, trasera y laterales) y `referencias/vw-t3-adventure/ficha-furgoneta-azul-1985_34_v2.jpeg` (las cuatro 3/4: altura de cámara y estilo).
> Hoja de sprites en pixel art retro de 16 bits de la misma furgoneta azul de las dos imágenes adjuntas, con 8 vistas en dos filas de 4, para completar un giro de 360° en pasos de 22,5°. El ángulo es lo que ha girado la furgoneta: 0° de frente, 90° de perfil con el morro hacia la derecha de la imagen, 180° de espaldas y 270° de perfil con el morro hacia la izquierda. Fila de arriba: 22,5°, 67,5°, 112,5° y 157,5°. Fila de abajo: 202,5°, 247,5°, 292,5° y 337,5°. Reglas obligatorias: la misma escala que las imágenes adjuntas (la furgoneta igual de alta en todas las vistas) y la misma línea de suelo; la misma altura de cámara que las vistas 3/4 adjuntas, un poco desde arriba; los mismos colores, contorno y tonos; las mismas llantas de aleación de 5 radios; mismo techo alto, ventanas, claraboya y rejillas; sin ningún logotipo ni marca; en la matrícula, delante y detrás, el texto «34GameSTD»; las cuatro ruedas enteras, sin cortar. Fondo liso #bad5ce, sin sombras en el suelo ni rejilla. Sin títulos: solo el ángulo en pequeño debajo de cada vista.

Dos formas válidas de entregarlo:
- **En dos tandas de 4** (la que se ha pasado a la dirección): tanda 1, lado izquierdo, con 22,5°, 67,5°, 112,5° y 157,5°; tanda 2, lado derecho, con 202,5°, 247,5°, 292,5° y 337,5°. Se guardan en `referencias/vw-t3-adventure/borradores/` como `giro-azul-1985-tanda1` y `giro-azul-1985-tanda2`.
- **En una sola hoja con las 8**: `referencias/vw-t3-adventure/ficha-furgoneta-azul-1985-giro16.png`.

Al revisar (agente): medir alto, largo y diámetro de rueda contra las vistas actuales (tolerancia ±2 px tras escalar) y comprobar que el giro no da saltos. Ojo: en la ficha actual el frontal y la trasera están a la altura de los ojos y las 3/4 un poco desde arriba; si el giro de 16 se nota a saltos, pedir las 16 vistas en la misma hoja y con la misma cámara.

**5. `rueda-superior-rodado` (ruedas de la furgo en el mapa)**
La vista superior del juego (`godot/assets/sprites/*/top_d*.png`) y la de la ficha no enseñan las ruedas: la carrocería las tapa. Para que se vea a las delanteras girar con el volante y a las cuatro rodar hace falta un dibujo nuevo; no se puede sacar recortando.
Medidas en el juego (13 px por metro): rueda de 0,65 m de diámetro y 0,19 m de ancho → unos 9x3 px en el juego, 34x10 px en la textura HD (x4). Asoman 1 px por cada lado de la carrocería.
Adjuntar: `referencias/vw-t3-adventure/ficha-furgoneta-azul-1985-v2.jpeg` (estilo y la vista superior).
> Hoja de sprites en pixel art retro de 16 bits con el mismo estilo que la imagen adjunta: un neumático de furgoneta visto desde justo encima, tumbado en horizontal (rueda hacia la derecha), en 3 fotogramas de una animación de rodado, uno al lado del otro y a la misma escala. Solo se ve la banda de rodadura: un rectángulo de puntas redondeadas, unas 3,4 veces más largo que ancho, con tacos de goma en líneas transversales. En cada fotograma los tacos están desplazados un tercio de la distancia entre dos tacos, para que al repetir 1-2-3 parezca que rueda. Colores: goma #272b2e, tacos claros #3e4347, contorno #131315. Sin llanta, sin sombra, sin texto, sin logotipos. Fondo liso #bad5ce. Dibújalo grande (unos 340 px de largo) para poder reducirlo sin perder los tacos.

Al revisar (agente): comprobar con las medidas que la escala y la línea de suelo coinciden entre los 3 archivos, que no queda ningún logo ni matrícula legible y que los colores están a menos de 10 de diferencia de los de arriba.

### Texto guía para la IA
Español:
> Convierte esta foto en pixel art retro de 16 bits, estilo hoja de sprites. Solo el objeto principal, sobre fondo liso de color #b8d6d1, sin texto, sin logotipos y sin matrículas. Contorno de 1 píxel casi negro (#131315), luz suave desde arriba, 3 tonos por material, colores planos sin degradados, sin antialias y sin tramado en el objeto. Paleta limitada: azules #1d2f5d #2d4e83 #9cbdd3, marrones #7e522a #976435 #b27f4c, blancos #e3e3e3, metal #74767e #a7b0b6, goma #272b2e, cristal #8ea5a6. Mantén las proporciones y los detalles reales de la foto.

English:
> Turn this photo into 16-bit retro pixel art, sprite-sheet style. Only the main object, on a flat #b8d6d1 background, no text, no logos, no license plates. 1-pixel near-black outline (#131315), soft light from above, 3 shades per material, flat colours with no gradients, no anti-aliasing and no dithering on the object. Limited palette: blues #1d2f5d #2d4e83 #9cbdd3, browns #7e522a #976435 #b27f4c, whites #e3e3e3, metal #74767e #a7b0b6, rubber #272b2e, glass #8ea5a6. Keep the real proportions and details of the photo.

## Estilo de las viñetas de la intro (patrón a seguir)

Sacado de las 3 viñetas con arte: `godot/assets/backgrounds/intro_sevilla_torre_oro_v1.jpg`, `intro_sevilla_atasco_v1.jpg` e `intro_interior_furgo_v2.jpg`, y de `config/intro_config.gd` y `scenes/intro.gd`. [M] = medido, [E] = estimado.

### Imagen
- Tamaño: 1488x720 px las tres, proporción 2,07:1 (más apaisada que 16:9). [M]
- En el juego: la pantalla es de 320x180, con una caja de texto negra de 40 px abajo, así que la imagen ocupa 320x140. Se muestra a escala 0,22-0,40 (unos 330-600 px de ancho visibles), con un desplazamiento o zoom lento de 4,5 s. Cada viñeta tiene su encuadre inicial y final en `intro_config.gd`. [M]
- Píxel aparente: 3-4 px de la imagen original (mediana de tramos de color iguales). A escala 0,26 eso es aproximadamente 1 píxel del juego. [M el tramo, E la equivalencia]
- Colores: 210.000-270.000 colores distintos por imagen. Es ruido de la compresión JPEG y de la IA, no paleta real. A la vista son unos 30-60 colores por imagen. [M el recuento bruto, E el efectivo]
- Paleta dominante (16 grupos medidos): [M]
  - Torre del Oro: azules de cielo y río `#2a87e2` `#0542af`, ocres de piedra `#d9ad6e` `#f0e2b2` y sombras `#4e351b` `#172a45`.
  - Atasco: arena `#c9ae83`, verde de árboles `#4c8f83` `#08391a`, azules `#2277b3` `#0b4aa3` y marrón `#716042`.
  - Interior: negros y oscuros `#01011d` `#022001` `#354341`, granate `#420d09`, cuero `#87745b` y cielo `#4e9bbb`.
- Contorno: oscuro (casi negro, azul o marrón muy oscuro) en figuras y objetos; no siempre de 1 px. [E]
- Sombreado: 3-4 tonos por superficie con tramado (dithering) en cielos, agua y follaje; las figuras llevan bloques planos. [E]
- Luz: día soleado y cálido (mediodía o primera hora de la tarde), sombras cortas, cielo azul intenso con nubes blancas. [E]
- Diferencia con las fichas: las viñetas son ilustración a todo color con tramado. La paleta cerrada de 33 colores es para fichas y sprites, no para viñetas.

### Encuadre y composición
- 1 (Torre del Oro): plano general en picado, como desde un dron. La furgo no aparece; la ciudad y el tráfico ocupan la mitad baja. [M]
- 2 (Atasco): plano general de una avenida atascada, desde arriba y en perspectiva. La furgo no se distingue. [M]
- 3 (Interior): plano medio desde el asiento de atrás, con el conductor de perfil a la izquierda (cara cortada, gafas y gorra), el volante y la calle atascada a través del parabrisas. [M]
- Texto: nunca dentro de la imagen; va en la caja negra de abajo. Lo importante tiene que caer en la franja central (desplazamiento y zoom). [M]

### Secuencia
- Paso entre viñetas: fundido a negro de 0,4 s (`FADE_S`). [M]
- Dentro de cada viñeta: desplazamiento o zoom suave de 4,5 s (seno, entrada y salida suaves). La 1 y la 2 llevan bocinas («PIII!», «¡PI PI!»…) que suben y se desvanecen, con un leve temblor, y una neblina ocre `#c9a66b` que llega al 40 %. La 3 lleva humo de 5 tubos de escape. [M]
- Texto: letra a letra (0,045 s por letra), Fredoka 12 px, blanco sobre caja negra de 40 px a todo el ancho. Avanza solo 2,5 s después de acabar el texto, o al tocar o pulsar Espacio o Enter. Botón «SALTAR »» arriba a la derecha (o Esc). [M]
- Sonido: la intro no tiene sonido propio. Las bocinas solo se ven, no se oyen. [M, por el código]
- Ritmo: una frase corta por viñeta, de 3 a 9 palabras. [M]

### Qué cuenta cada viñeta
1. Torre del Oro: «Otra semana igual.» (la rutina)
2. Atasco: «Ruido, prisas, humo.» (el agobio)
3. Interior de la furgo, atascado: «Necesito salir de aquí.» (la decisión)
4. Placeholder (rectángulos «Furgo» en la calle): «Ella siempre está lista.»
5. Placeholder (carretera y bosque): «Rumbo al bosque. Sin plan. Solo un buen spot.»

### Receta para las viñetas nuevas
Encargo a Gemini: adjuntar `intro_interior_furgo_v2.jpg` como ejemplo de estilo (y `intro_sevilla_atasco_v1.jpg` si sale ciudad). En las que salga la furgo, adjuntar también la ficha de la furgo y `canon/llanta.png`. Texto base para pegar antes de la descripción:

> Pixel art de 16 bits con el mismo estilo que la imagen adjunta: píxeles visibles de unos 4 px, contorno oscuro, sombreado con 3-4 tonos y tramado en el cielo y la vegetación, luz cálida de tarde soleada y colores intensos. Formato apaisado de 1488x720 píxeles, con lo importante en la franja central. Sin texto, sin letreros legibles, sin logotipos ni marcas y sin matrículas. Si sale la furgoneta, que sea exactamente la de la ficha adjunta, con las llantas de la imagen de la llanta.

Descripciones (se añaden al texto base):
- Viñeta 4: «Plano medio en una calle de Sevilla al atardecer: la furgoneta camper azul de la ficha adjunta aparcada junto a la acera, con la puerta corredera abierta y una mochila y una nevera junto a ella, lista para salir.»
- Viñeta 5: «Plano general desde detrás: la furgoneta azul se aleja por una carretera comarcal que sale de la ciudad; al fondo, lomas con pinos y olivos bajo un cielo de tarde.»
- Pinchazo: ver «Escena del pinchazo» más abajo.
- Grúa: «Plano general en un arcén de tierra: la furgoneta azul subida a la plataforma de una grúa blanca sin rótulos, el conductor de espaldas hablando con el gruista. Luz de tarde.»
- Final: «Plano general al anochecer en un claro del bosque: la furgoneta azul nivelada sobre calzos, con el toldo abierto, una silla plegable y una lámpara encendida. Cielo malva con las primeras estrellas.»

### Método con Gemini (aceptado por la dirección)
1. El agente prepara el encargo: el texto y las referencias que hay que adjuntar.
2. La dirección lo genera en Gemini y lo guarda en `referencias/vw-t3-adventure/borradores/`.
3. El agente lo revisa con esta guía.
4. Cuando la dirección lo aprueba, el agente lo limpia (paleta, fondo, tamaño) y lo integra en el juego.

## Escenas (viñetas)

Las escenas no son fichas: siguen el estilo de las viñetas de la intro (`godot/assets/backgrounds/intro_*.jpg`, `transicion_campo.png`). Es pixel art de 16 bits ilustrado, a todo color, con tramado (dithering) permitido en cielos y fondos, luz cálida de tarde y contorno oscuro en las figuras. La paleta cerrada se aplica a la furgo y a los objetos que salen en las fichas.
- Formato: 1488x720 px (unos 2:1, igual que las de la intro). El juego las muestra a 320x180 con un pequeño desplazamiento de cámara, así que lo importante va en el centro (zona 16:9).
- Sin texto, sin logos ni marcas y sin matrículas legibles.

### Escena del pinchazo (3 viñetas)
Adjuntar en Gemini: la ficha `dehler-profi-v2-azul.jpg`, `canon/llanta.png`, una viñeta de la intro como referencia de estilo (`intro_interior_furgo_v2.jpg`) y la foto real del pinchazo si la hay.
1. Plano general: carretera comarcal entre olivos y pinos, media tarde. La furgoneta azul parada en el arcén, un poco caída hacia la rueda delantera derecha, con el intermitente encendido.
   - ES: «Pixel art de 16 bits, mismo estilo que la imagen de referencia de la intro. Plano general de una carretera comarcal española entre olivos y pinos, a media tarde con luz cálida. La furgoneta camper azul de la ficha adjunta está parada en el arcén, algo hundida hacia la rueda delantera derecha, con el intermitente naranja encendido. Formato apaisado 1488x720, lo importante en el centro. Sin texto, sin logotipos, sin matrículas.»
   - EN: «16-bit pixel art, same style as the attached intro reference. Wide shot of a Spanish country road between olive and pine trees, mid-afternoon warm light. The blue camper van from the attached sheet is stopped on the hard shoulder, sagging slightly towards the front right wheel, orange indicator on. Landscape 1488x720, key content centred. No text, no logos, no license plates.»
2. Primer plano de la rueda pinchada: neumático aplastado contra el asfalto, llanta de serie con tapacubos liso y un clavo en la goma.
   - ES: «Pixel art de 16 bits, mismo estilo. Primer plano a ras de suelo de la rueda delantera derecha de la furgoneta azul: el neumático está pinchado y aplastado contra el asfalto, con un clavo clavado en la banda de rodadura. La llanta es exactamente la de la imagen adjunta (acero con tapacubos liso, sin logo). Se ve el borde de la carrocería azul y el arco de la rueda. Formato 1488x720. Sin texto, sin logotipos.»
   - EN: «16-bit pixel art, same style. Ground-level close-up of the blue van's front right wheel: the tyre is flat and squashed against the asphalt, with a nail stuck in the tread. The wheel rim is exactly the attached one (steel with a plain hubcap, no logo). The edge of the blue bodywork and the wheel arch are visible. Landscape 1488x720. No text, no logos.»
3. El momento de decidir: el personaje (de espaldas, sin cara reconocible) junto a la furgo, con la rueda de repuesto y el gato a un lado y el móvil en la mano.
   - ES: «Pixel art de 16 bits, mismo estilo. Una persona de espaldas, con gorra, de pie junto a la furgoneta azul averiada en el arcén. A un lado, en el suelo, la rueda de repuesto (misma llanta adjunta) y un gato; en la mano, un móvil. Atardecer cálido, carretera vacía. Formato 1488x720. Sin texto, sin logotipos, sin matrículas, sin cara reconocible.»
   - EN: «16-bit pixel art, same style. A person seen from behind, wearing a cap, standing next to the broken-down blue van on the hard shoulder. On the ground beside them, the spare wheel (same attached rim) and a car jack; a phone in their hand. Warm sunset, empty road. Landscape 1488x720. No text, no logos, no license plates, no recognisable face.»

## Referencias canónicas

- Referencias canónicas: fotos en `referencias/vw-t3-adventure/canon/` del estudio (fuera del repo del juego). Todo sprite que incluya ese elemento (p. ej. la llanta) se dibuja siguiendo la canónica; si a la foto de partida le falta información, se toma de la canónica.
- Llanta (decidido por la dirección el 2026-12-18): la de serie de TODAS las furgonetas es la n0, acero con tapacubos liso y sin logo (`ficha-llantas-n0-v2.png`, copiada como `canon/llanta.png`, que es la llanta canónica). Las nN (n1 all-terrain, etc.) son mejoras. La foto de la llanta real de la furgoneta azul (`llantadehler.jpg`) queda solo como referencia de la furgo real, no canónica.
- Los sprites actuales de las furgos (fichas v2 y `godot/assets/`) llevan otras llantas. En la v1 no se aprecia durante la partida, así que no se rehacen ahora. Las fichas y canónicas sientan las bases para la v2 (furgo en 3D), donde estos detalles sí se verán.
