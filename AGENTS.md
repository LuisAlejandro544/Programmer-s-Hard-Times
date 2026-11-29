# Reglas para Agentes (`AGENTS.md`)

Instrucciones obligatorias para cualquier agente o desarrollador que modifique este repositorio.

1. **No tocar el entorno web salvo petición explícita:** La carpeta `src/` (React/Vite) debe mantenerse como un simple "Hello, World!" sin lógica ni contenido de Godot. El juego está en `game/`.
2. **Modularidad estricta:** Mantén separadas las escenas (`.tscn`), los scripts de pantalla (`scripts/*.gd`), los popups (`scripts/ui/*.gd`), los datos/fórmulas (`game/godot/lua/*.lua`) y el núcleo nativo (`game/rust/src/*.rs`). No metas toda la UI ni toda la lógica en un solo archivo.
3. **Documentación dentro del código:** Todo archivo `.rs`, `.lua`, `.gd` o `.sh` debe incluir comentarios claros en español explicando para qué sirve y la lógica no obvia que contiene.
4. **Cero `.svg` para gráficos del juego:** Todos los sprites y escenarios deben generarse en código Pixel Art (`pixel_art.rs`) o recursos raster importados; nunca agregues `.svg` al proyecto Godot.
5. **Licencias sin copyleft ni atribución obligatoria:** No añadas dependencias, librerías ni assets que exijan abrir el código fuente del juego ni mostrar créditos obligatorios.
6. **Soporte obligatorio de 32 y 64 bits Android:**
   - Conserva `[target.'cfg(target_pointer_width = "32")'.dependencies]` con `__variant-ffi-marshal` en `game/rust/Cargo.toml`.
   - Conserva `include_filter="*.lua"` y ambos presets (`Android_arm64` y `Android_arm32`) en `game/godot/export_presets.cfg`.
   - Evita nombres de marcas comerciales protegidas en archivos o textos del juego (usa equivalentes ficticios como `CommoBox 64`).
7. **Diseño cómodo para móvil horizontal (`1280×720`):**
   - No cambies diseños existentes salvo que se pida.
   - Usa `ScrollContainer` en listas/formularios para soportar la escala de UI (`80%–125%`) sin cortes ni textos encimados, ignorando la escala de fuente del sistema operativo.
8. **Verificación obligatoria tras editar:**
   - Ejecuta `cargo test` en `game/rust`.
   - Ejecuta `godot --headless --audio-driver Dummy --path game/godot --quit-after 2` para comprobar que las escenas y GDExtension arrancan sin errores.
   - Valida sintaxis de scripts con `bash -n scripts/*.sh`.
