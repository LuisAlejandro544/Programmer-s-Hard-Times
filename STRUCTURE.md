# Estructura del Proyecto

Árbol de directorios y propósito de cada módulo dentro del repositorio.

```text
/
├── .github/workflows/
│   └── build-android-debug.yml     # CI de GitHub Actions que genera APKs Debug 64 y 32 bits
├── scripts/                        # Scripts Bash modulares para CI/compilación Android
│   ├── setup_android_deps.sh       # Instala Rust 1.100.1, cargo-ndk, NDK, Godot 4.7.2 y templates
│   ├── setup_debug_keystore.sh     # Decodifica firma desde Secrets o genera keystore Debug
│   ├── build_rust_android.sh       # Ejecuta cargo test y compila .so para arm64-v8a y armeabi-v7a
│   └── export_android_apks.sh      # Exporta dos APKs Debug separados con Godot headless
├── game/
│   ├── VERSIONS.json               # Registro de versiones exactas (Godot, Rust, Lua, crates)
│   ├── rust/                       # Extensión nativa GDExtension (`mobile_game_core`)
│   │   ├── Cargo.toml              # Dependencias: godot 0.5.6 (api-4-7), mlua 0.12.3 (lua55), serde
│   │   ├── rust-toolchain.toml     # Fija Rust 1.100.1 y targets Android 32/64 bits
│   │   └── src/
│   │       ├── lib.rs              # Registro GDExtension (`gdext_rust_init`)
│   │       ├── pixel_art.rs        # Generador RGBA8 Pixel Art 2D/2.5D (sin .svg)
│   │       ├── pixel_logos.rs      # Generador RGBA8 de logos 24x24 (empresas, motores, PCs, webs)
│   │       ├── lua_bridge.rs       # VM embebida Lua 5.5.1 y serialización JSON vía Serde
│   │       └── simulation.rs       # `SimulationCore`: validación, ticks, puente Lua y tests
│   └── godot/                      # Proyecto Godot 4.7.2 (horizontal 1280x720)
│       ├── project.godot           # Configuración global, autoloads, ETC2/ASTC y renderizador Mobile
│       ├── export_presets.cfg      # Presets `Android_arm64` y `Android_arm32` (incluye *.lua)
│       ├── rust_lua.gdextension    # Mapeo de librerías nativas Linux y Android 64/32 bits
│       ├── assets/sfx/             # 14 efectos de sonido .wav (Kenney CC0)
│       ├── lua/
│       │   ├── catalog_1980s.lua   # Motores, stacks, PCs con specs, temas, techs, logos y rivales
│       │   └── simulation_rules.lua# Críticas 1-10, peso/optimización, XP gradual y competidores
│       ├── scenes/                 # Escenas Godot independientes (.tscn)
│       │   ├── main_menu.tscn
│       │   ├── loading_screen.tscn
│       │   ├── character_creator.tscn
│       │   └── garage_world.tscn
│       └── scripts/                # Controladores GDScript modulares
│           ├── theme_builder.gd    # Tema visual "Terminal Hearth"
│           ├── autoload/
│           │   ├── audio_manager.gd# Pool de AudioStreamPlayer para SFX
│           │   └── game_state.gd   # Estado global, XP, investigación, rivales, logos y guardado JSON
│           ├── main_menu.gd
│           ├── loading_screen.gd
│           ├── character_creator.gd
│           ├── garage_world.gd
│           └── ui/                 # Popups y paneles modulares
│               ├── options_popup.gd
│               ├── action_menu_popup.gd
│               ├── project_wizard_popup.gd
│               ├── dev_progress_panel.gd
│               ├── review_results_popup.gd
│               ├── servers_portfolio_popup.gd
│               ├── research_popup.gd
│               └── competitors_popup.gd
└── src/                            # Entorno web Vite/React ("Hello, World!" sin Godot)
```
