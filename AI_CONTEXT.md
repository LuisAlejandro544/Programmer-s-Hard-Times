# AI Context — Programmer's Hard Times

Contexto técnico resumido para que cualquier agente o asistente comprenda rápidamente la arquitectura real del código sin asumir integraciones inexistentes.

## 1. Versiones Fijadas
- **Godot Engine:** `4.7.2-stable` (`config_version=5`, renderizador `mobile`, resolución horizontal `1280×720`, orientación `0`).
- **Rust:** `1.100.1` (edición `2024`).
- **godot-rust (`gdext`):** crate `godot = "0.5.6"` con `features = ["api-4-7"]`.
- **Lua:** `5.5.1` compilado estáticamente dentro de Rust mediante `mlua = "0.12.3"` (`features = ["lua55", "vendored", "serde"]`).

## 2. Flujo de Datos (GDScript ↔ Rust ↔ Lua 5.5.1)
1. `GameState` (`autoload`) instancia `SimulationCore` y `PixelSpriteFactory` desde GDExtension.
2. `SimulationCore::init()` precarga `catalog_1980s.lua` y `simulation_rules.lua` embebidos con `include_str!` para garantizar disponibilidad inmediata incluso si un empaquetado omite archivos sueltos. Además, `GameState` lee `res://lua/*.lua` vía `FileAccess` (empaquetados gracias a `include_filter="*.lua"` en `export_presets.cfg`) y permite recargarlos dinámicamente.
3. Toda comunicación compleja entre Lua 5.5.1, Rust y GDScript viaja en **JSON** (`serde_json` en Rust ↔ `JSON.parse_string()` / `JSON.stringify()` en GDScript), incluyendo `evaluate_game`, `evaluate_web`, `estimate_game_footprint` y `simulate_competitors_step` vía `call_lua_rule_json`.
4. Los gráficos 2D/2.5D y logos `24×24` se generan como arreglos `RGBA8` (`PackedByteArray`) en `pixel_art.rs` y `pixel_logos.rs`, y se convierten en `ImageTexture` con `TEXTURE_FILTER_NEAREST` en Godot. **No se usan archivos `.svg`**.

## 3. Reglas Clave de Simulación Implementadas
- **Progresión lenta de atributos:** `stat_xp` acumula progreso fraccional (`0.0–1.0`) tras cada proyecto y bug corregido, subiendo los 7 atributos gradualmente hasta `MAX_STAT_CAP = 50`.
- **Hardware, Peso y Optimización:** Cada plataforma define `cpu_max_power`, `gpu_max_power`, `ram_common_kb`, `ram_max_kb`, `storage_common_kb` y `storage_max_kb`. `estimate_game_footprint` penaliza ventas y notas si el juego excede lo que tiene la mayoría de usuarios (`ram_common_kb` / `storage_common_kb`) o el máximo del hardware.
- **Competidores y Capital Estimado:** `simulate_competitors_step` actualiza `real_capital` internamente según los lanzamientos de cada empresa rival y expone al jugador únicamente `estimated_capital` con variación determinista redondeada.

## 4. Regla Crítica de 32 bits en Android (`armeabi-v7a`)
- `godot-core 0.5.6` define `RustVariant` con `align(8)`, mientras `godot-ffi` define `OpaqueVariant` con `align(4)` en arquitecturas de 32 bits.
- Por ello `game/rust/Cargo.toml` activa `__variant-ffi-marshal` bajo `[target.'cfg(target_pointer_width = "32")'.dependencies]` y `scripts/build_rust_android.sh` protege la aserción estática en `rust_variant.rs` con `#[cfg(not(feature = "variant-ffi-marshal"))]`.
- Nunca elimines esa configuración si necesitas compilar el APK de 32 bits.

## 5. UI, Escala e Idioma
- Paleta: *Terminal Hearth* (`#1E242B`, `#2D3741`, `#4A5568`, `#F3EFE6`, `#A0AAB2`, `#FFB000`, `#52796F`, `#9E4733`).
- `GameState.apply_ui_scale()` fuerza `ThemeDB.fallback_font_size = 16` y ajusta `get_tree().root.content_scale_factor` (`0.80` a `1.25`, defecto `1.0`), ignorando el tamaño de fuente configurado en el sistema operativo.
- Las pantallas y popups usan `ScrollContainer` en paneles densos para evitar solapamientos al aumentar la escala de UI.
