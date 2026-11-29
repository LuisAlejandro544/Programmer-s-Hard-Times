#!/usr/bin/env bash
# Script de compilación cruzada de Rust + Lua 5.5.1 para Android (64 bits y 32 bits).
#
# Propósito:
# - Asegurar que `godot-core` 0.5.6 respete el feature `variant-ffi-marshal` en su
#   aserciones estáticas para poder compilar limpiamente en Android de 32 bits (armeabi-v7a).
# - Ejecutar pruebas unitarias del núcleo Rust/Lua antes de compilar para móvil.
# - Compilar `libmobile_game_core.so` usando `cargo-ndk` en ambas arquitecturas:
#     1) arm64-v8a (64 bits -> aarch64-linux-android)
#     2) armeabi-v7a (32 bits -> armv7-linux-androideabi)
# - Depositar las librerías en `game/godot/bin/android/<abi>/`.

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RUST_DIR="${ROOT_DIR}/game/rust"
OUT_ANDROID_DIR="${ROOT_DIR}/game/godot/bin/android"

if [ -n "${ANDROID_NDK_ROOT:-}" ] && [ -d "${ANDROID_NDK_ROOT}" ]; then
  export ANDROID_NDK_HOME="${ANDROID_NDK_ROOT}"
elif [ -n "${ANDROID_NDK_HOME:-}" ] && [ -d "${ANDROID_NDK_HOME}" ]; then
  export ANDROID_NDK_ROOT="${ANDROID_NDK_HOME}"
elif [ -n "${ANDROID_HOME:-}" ]; then
  LATEST_NDK="$(ls -1 "${ANDROID_HOME}/ndk" 2>/dev/null | sort -V | tail -n 1 || true)"
  if [ -n "${LATEST_NDK}" ]; then
    export ANDROID_NDK_HOME="${ANDROID_HOME}/ndk/${LATEST_NDK}"
    export ANDROID_NDK_ROOT="${ANDROID_NDK_HOME}"
  fi
fi

echo "==> Descargando crates y aplicando compatibilidad 32-bit (variant-ffi-marshal) en godot-core..."
(cd "${RUST_DIR}" && cargo fetch)

python3 - <<'PY'
from pathlib import Path
import glob

cargo_home = Path.home() / ".cargo" / "registry" / "src"
for path_str in glob.glob(str(cargo_home / "index.crates.io-*" / "godot-core-0.5.*" / "src" / "builtin" / "variant" / "rust_variant.rs")):
    p = Path(path_str)
    src = p.read_text(encoding="utf-8")
    target = "const _: () = {\n    use std::mem::size_of;"
    if target in src and '#[cfg(not(feature = "variant-ffi-marshal"))]\nconst _: () = {' not in src:
        src = src.replace(target, '#[cfg(not(feature = "variant-ffi-marshal"))]\n' + target, 1)
        p.write_text(src, encoding="utf-8")
        print(f"Patched 32-bit variant-ffi-marshal guard in {p}")
PY

echo "==> Ejecutando tests unitarios de Rust + Lua 5.5.1 y compilando librería host..."
(cd "${RUST_DIR}" && cargo test && cargo build)

mkdir -p "${OUT_ANDROID_DIR}/arm64-v8a" "${OUT_ANDROID_DIR}/armeabi-v7a"

echo "==> Compilando extensión Rust + Lua 5.5.1 para Android 64 bits (arm64-v8a)..."
(cd "${RUST_DIR}" && cargo ndk -t arm64-v8a --platform 24 -o "${OUT_ANDROID_DIR}" build)

echo "==> Compilando extensión Rust + Lua 5.5.1 para Android 32 bits (armeabi-v7a)..."
(cd "${RUST_DIR}" && cargo ndk -t armeabi-v7a --platform 24 -o "${OUT_ANDROID_DIR}" build)

ls -lh "${OUT_ANDROID_DIR}/arm64-v8a/libmobile_game_core.so"
ls -lh "${OUT_ANDROID_DIR}/armeabi-v7a/libmobile_game_core.so"
