# README_AI — Guía Rápida para Extender el Proyecto con IA

Guía práctica para pedir o implementar nuevas funciones en **Programmer's Hard Times** manteniendo el proyecto estable.

## Cómo extender cada capa

### 1. Agregar lenguajes, motores, hardware, temas, tecnologías o competidores (Lua 5.5.1)
- **Archivo de datos:** `game/godot/lua/catalog_1980s.lua`
  - Añade entradas en `M.LANGUAGES`, `M.GAME_FRAMEWORKS`, `M.WEB_STACKS`, `M.PLATFORMS` (con `cpu_max_power`, `gpu_max_power`, `ram_common_kb`, `ram_max_kb`, `storage_common_kb`, `storage_max_kb`), `M.GAME_TOPICS`, `M.WEB_TOPICS`, `M.TECHNOLOGIES`, `M.WEB_LOGOS`, `M.COMPETITORS` o `M.SERVER_TIERS`.
  - Mantén nombres inventados/equivalentes sin riesgo de marcas protegidas.
- **Archivo de fórmulas:** `game/godot/lua/simulation_rules.lua`
  - Ajusta `estimate_game_footprint(input)`, `evaluate_game(input)`, `evaluate_web(input)` o `simulate_competitors_step(input)` (incluyendo `stat_xp_gains` y el cálculo impreciso de `estimated_capital`).
- *Nota:* Al compilar Rust (`cargo build` / `cargo ndk`), `simulation.rs` incluye estos `.lua` vía `include_str!` y Godot también los empaqueta en el APK mediante `include_filter="*.lua"`.

### 2. Agregar nuevos sprites y logos Pixel Art por código (Rust)
- **Sprites y garaje:** `game/rust/src/pixel_art.rs`
- **Logos `24×24` (empresas, motores, plataformas, webs):** `game/rust/src/pixel_logos.rs`
- Usa `PixelCanvas` (`set_px`, `fill_rect`, `draw_rect_outline`) y agrega un nuevo caso en `build_logo_rgba(logo_id)` o un nuevo método `#[func]` en `PixelSpriteFactory`.
- En GDScript, obtén cualquier logo en caché con `GameState.get_logo_texture(logo_id)`.

### 3. Agregar nuevas pantallas o popups (GDScript)
- Crea una escena `.tscn` dedicada bajo `game/godot/scenes/` (para pantallas completas) o una clase `PanelContainer` en `game/godot/scripts/ui/` (para popups como `research_popup.gd` y `competitors_popup.gd`).
- Aplica siempre `ThemeBuilder.build_theme()` y utiliza `ScrollContainer` para mantener compatibilidad con la opción **Tamaño Interfaz (`80%–125%`)**.
- Conecta sonidos de `AudioManager` (`play_click()`, `play_confirm()`, `play_error()`, `play_coin()`, etc.).

### 4. Comandos clave de validación
```bash
# 1. Tests de lógica Lua + Rust
cd game/rust && cargo test

# 2. Compilar extensión nativa local para Godot Linux
cd game/rust && cargo build

# 3. Check de compilación en 32 bits (requiere target i686 o cargo-ndk)
cd game/rust && cargo check -p godot --target i686-unknown-linux-gnu

# 4. Prueba de arranque Godot headless
godot --headless --audio-driver Dummy --path game/godot --quit-after 2
```
