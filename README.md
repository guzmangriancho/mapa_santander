# Santander 1:1 — mapa para Godot

Recreación 3D de Santander (y Somo, Loredo, Pedreña, Mortera, Bezana, Liencres…) a escala 1:1,
en Godot 4.7. Geometría sacada de geografía real: terreno IGN, ortofoto PNOA, edificios del
Catastro y calles/POIs de OpenStreetMap, todo en EPSG:25830 y pasado a metros (1 unidad = 1 m).

## Estructura

- `game/` — proyecto Godot. Se abre desde `game/project.godot`.
- `assets/` — biblioteca de modelos GLB, texturas y materiales (`biblioteca/`) y las colocaciones
  por zona (`mapa/zonas/`).
- `data/processed/world/` — el mundo ya generado: 466 chunks de 500 × 500 m con mallas de terreno,
  edificios, calzada, peatonal y sus grafos. Es lo que carga el juego.
- `pipeline/` — scripts Python que generan `data/processed/world/` a partir de los datos de origen.
- `config/` — parámetros del pipeline.

## Abrirlo

1. Godot 4.7 (Forward+).
2. Antes de abrir, enlaza la biblioteca dentro del proyecto:

   ```
   python3 pipeline/sync_game_assets.py
   ```

3. Importa `game/project.godot`.

El mundo ya viene generado: para recorrerlo no hace falta ejecutar el pipeline. `pipeline/` sí
necesita los datos de origen (MDT05 del IGN, ortofoto PNOA, Catastro y OSM recortados en
EPSG:25830), que no están en este repositorio.

## Atribuciones

- OpenStreetMap: © colaboradores de OpenStreetMap, ODbL 1.0.
- Catastro: Dirección General del Catastro, Ministerio de Hacienda (ES.SDGC).
- IGN / SCNE: obra derivada de PNOA Máxima Actualidad y MDT05, CC BY 4.0.
