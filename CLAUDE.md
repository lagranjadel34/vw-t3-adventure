# Pernocta: A Camper Adventure — Reglas para Claude

Juego indie top-down en pixel art, estilo GTA 1, de 34GameStudio. El personaje no tiene nombre fijo: quien juega escribe el suyo al empezar (`Settings.player_name`).
Guion: ciudad caótica -> salir en la furgo -> bosque -> encontrar spot -> acampar -> FIN.

Estado: `docs/HITOS.md`.

## Prioridad
- **Manda el `CLAUDE.md` del estudio** (`~/34GameStudio/CLAUDE.md`). Este archivo solo añade lo propio del juego.
- Nombre del juego: «Pernocta: A Camper Adventure». El repositorio, el package y el APK siguen llamándose `vw-t3-adventure` hasta el traslado del repo: no los cambies.
- Autoría pública: «34GameStudio». Nunca nombres de personas reales en el juego, los créditos ni los textos públicos.

## Forma de trabajo
- Español de España, pasos pequeños. Explica cada comando con una frase sencilla en español.
- Trabajo por tareas T-xxx (`~/34GameStudio/production/tasks/`) y por fases, con aprobación de la dirección al cerrar cada una.
- Separa hechos (probado) de hipótesis (sin probar). No inventes resultados de pruebas.
- Nada de commits automáticos: commit solo con permiso de la dirección. Mensajes en español.
- Rama `master` por ahora (pasará a `main` con el traslado).
- **Cada push a `master` publica una Release pública** (GitHub Actions genera el APK). Por eso push y Releases son **nivel D**: solo con permiso expreso de la dirección.
- Nivel de riesgo propuesto: 2 (pendiente de confirmar; ver `~/34GameStudio/studio/standards/seguridad.md`).
- No toques `.github/`, `godot/export_presets.cfg` ni secretos sin una tarea aprobada para ello.

## Motor y pruebas
- **Godot 4.5 (GDScript) en `godot/`**, renderer GL Compatibility. Objetivo: APK Android (y escritorio).
- **Godot 4.5.1** (el mismo del workflow) está en `~/Aplicaciones/godot-4.5.1/`, con el atajo `godot` en `~/.local/bin`. Sin plantillas de exportación: el APK lo sigue generando el workflow.
- Tests: `godot --headless --path godot -s res://tests/<nombre>.gd` (sin errores = pasa). Juego: `godot --path godot` (o F5 en el editor).
- La versión Phaser 3 + TypeScript (`src/`, `public/`) queda congelada como referencia: solo se toca si hace falta.

## Reglas técnicas
- Resolución lógica 320x180 (stretch `canvas_items`, se dibuja a la resolución de la pantalla: tiles pixelados con filtro nearest, furgo y polígonos nítidos; líneas con `GameConfig.LINE_WIDTH`). Tiles 16x16.
- Cámara top-down. Controles: WASD/flechas y, en táctil, joystick flotante (mitad izquierda) = volante y pedales en pantalla (abajo derecha) = acelerar/frenar; sin acelerador no hay potencia; palanca de cambios encima de los pedales (deslizar = subir/bajar, toque = auto/manual; teclado Q/E/M). Zonas de toque >= `TAP_MIN_HEIGHT` (`godot/config/game_config.gd`).
- Estructura: assets en `godot/assets/`, escenas en `godot/scenes/`, entidades en `godot/entities/`, UI en `godot/ui/`, configuración en `godot/config/`.
- Constantes (tamaños, velocidades, textos) en `godot/config/`. Sin números mágicos.
- Mapas con Tiled (JSON), cargados en runtime por `godot/scripts/tiled_map.gd`.
- Placeholders (rectángulos) hasta tener arte. No inventes sprites.
- Ajustes guardados con `Settings` (`godot/scripts/settings.gd`): al cargar se valida cada valor.
- Docs: `docs/HITOS.md` (estado), `docs/VEHICULOS.md` (furgos), `docs/ARTE.md` (arte y referencias en `docs/arte/`), `docs/historico/` (etapa Phaser y migración).

## Versiones
- El APK de cada Release se instala con Obtainium: no adjuntes el APK en el chat.
- Tras una Release (siempre con permiso), añade al principio de `## Versiones` de `README.md` la entrada `### 0.1.N · fecha` (N = número de `apk-N`) con los cambios en lenguaje de jugador.
