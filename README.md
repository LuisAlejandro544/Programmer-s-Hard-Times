# Programmer's Hard Times

Simulador de desarrollo de videojuegos y servicios web en vista cenital inclinada (**2.5D Pixel Art**) ambientado desde **1984** hasta la era moderna, construido para dispositivos móviles Android (32 y 64 bits) en formato horizontal.

## Stack Tecnológico

- **Motor gráfico y UI:** Godot Engine `4.7.2-stable` (GDScript, renderizador Mobile).
- **Núcleo nativo (GDExtension):** Rust `1.100.1` (`godot` crate `0.5.6` con `api-4-7`).
- **Motor de reglas y catálogo:** Lua `5.5.1` embebido estáticamente en Rust mediante `mlua` `0.12.3` (`lua55`, `vendored`, `serde`).
- **Gráficos:** Pixel Art 2D/2.5D y logos `24×24` generados 100% por código en Rust (`pixel_art.rs` y `pixel_logos.rs`, `ImageTexture` RGBA8 con filtro `Nearest`, sin archivos `.svg`).
- **Audio:** Efectos de sonido `.wav` bajo licencia **CC0 1.0** (Kenney Interface Sounds).
- **Entorno Web (`src/`):** Placeholder "Hello, World!" en React + Vite + Tailwind (el juego principal es exclusivamente móvil).

## Características Actuales

- **Menú Principal, Carga y Opciones:** *Nueva Partida*, *Cargar Partida Guardada* (`user://savegame.json`), *Opciones* (volumen SFX, escala de interfaz `80%–125%` independiente del tamaño de letra del sistema, consejos y velocidad) y pantallas de carga animadas con consejos desde Lua.
- **Creador de Personaje (1984):** Personalización visual en Pixel Art en tiempo real, 7 atributos (*Diseño*, *Programación*, *Velocidad*, *Investigación*, *Arreglo de bugs*, *Sistemas* y *Producto*) con tope máximo de `50`, y elección de lenguaje experto inicial.
- **Progresión gradual de atributos:** Al completar videojuegos o webs y corregir bugs, los 7 atributos acumulan experiencia gradual (`stat_xp`) y suben poco a poco hasta el límite de `50`.
- **Competencia viva con logos Pixel Art:** Empresas competidoras con nombres inventados (*ForjaBit Interactiva*, *Estrella Azul Soft*, *Nexo Redes & Datos*, *SolNaciente Arcade*, *HiperRed Comunicaciones*, *Vértice Digital*, *Búho Web Systems*), logos propios en Pixel Art, lanzamientos periódicos según su especialidad (juegos o webs) y visualización de su **capital estimado** (nunca el saldo real exacto).
- **Motores de época, PCs y especificaciones de hardware:** Motores populares por época con logos propios (*SpriteCore 64*, *ScummScript 87*, *RayCore 3D*, *PixelRPG Studio*, *Irreal Engine 98*, *SpriteMaker 99*, *PocketEngine 2D*, *HyperPHP 95*, *NodeWave JS*) y aparición progresiva de plataformas (*CommoBox 64*, *PC-88 Clásica*, *Amigo 500*, *PC-486 DX*, *PlaySphere 1*, *PC Pentia II-98*, *PocketPhone Touch*) con CPU, GPU, **RAM común y máxima**, y **almacenamiento común y máximo**.
- **Peso y optimización de videojuegos:** Cada videojuego calcula su peso en disco, RAM requerida y optimización (%) comparándolo frente a lo que tiene la **mayoría de usuarios** (RAM y almacenamiento comunes).
- **Investigación de temas, tecnologías y logos web:** Pantalla dedicada para investigar nuevos temas de juegos y webs, tecnologías de motor/web (compresión RLE/LZW, audio FM, caché, GZIP, SQL, etc.) equipables dentro de cada motor o stack, y selector de **logos Pixel Art** para las webs creadas.

## Compilación en Android (GitHub Actions)

El workflow `.github/workflows/build-android-debug.yml` compila y publica dos APKs Debug independientes como artifacts:
- `apk-debug-arm64-v8a-64bit` (`ProgrammersHardTimes-arm64-v8a-debug.apk`)
- `apk-debug-armeabi-v7a-32bit` (`ProgrammersHardTimes-armeabi-v7a-debug.apk`)

### Secrets recomendados para firma Debug en GitHub
Configura en **Settings → Secrets and variables → Actions**:
- `ANDROID_DEBUG_KEYSTORE_BASE64`: Archivo `.keystore` / `.jks` codificado en Base64 en una sola línea.
- `ANDROID_DEBUG_KEY_ALIAS`: Alias de la llave (ej. `androiddebugkey`).
- `ANDROID_DEBUG_KEYSTORE_PASSWORD`: Contraseña del keystore (ej. `android`).
- `ANDROID_DEBUG_KEY_PASSWORD`: Contraseña de la llave/alias.

*(Si aún no se configuran los Secrets, `scripts/setup_debug_keystore.sh` genera un keystore Debug estándar automáticamente para no bloquear la compilación).*

## Pruebas locales

```bash
# Pruebas unitarias del núcleo Rust + Lua 5.5.1
cd game/rust && cargo test

# Verificación headless en Godot 4.7.2
godot --headless --audio-driver Dummy --path game/godot --quit-after 2
```
