#!/usr/bin/env bash
# Script de compilación cruzada de Rust + Lua 5.5.1 para Android (64 bits y 32 bits).
#
# Propósito:
# - Ejecutar pruebas unitarias del núcleo Rust/Lua antes de compilar para móvil.
# - Compilar `libmobile_game_core.so` usando `cargo-ndk` (para que Lua 5.5.1 en C
#   compile limpiamente con el NDK) en ambas arquitecturas:
#     1) arm64-v8a (64 bits -> aarch64-linux-android)
#     2) armeabi-v7a (32 bits -> armv7-linux-androideabi)
# - Depositar las librerías en `game/godot/bin/android/<abi>/`.

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RUST_DIR="${ROOT_DIR}/game/rust"
OUT_ANDROID_DIR="${ROOT_DIR}/game/godot/bin/android"

if [ -z "${ANDROID_NDK_HOME:-}" ] && [ -n "${ANDROID_HOME:-}" ]; then
  LATEST_NDK="$(ls -1 "${ANDROID_HOME}/ndk" 2>/dev/null | sort -V | tail -n 1 || true)"
  if [ -n "${LATEST_NDK}" ]; then
    export ANDROID_NDK_HOME="${ANDROID_HOME}/ndk/${LATEST_NDK}"
  fi
fi

echo "==> Ejecutando tests unitarios de Rust + Lua 5.5.1..."
(cd "${RUST_DIR}" && cargo test)

mkdir -p "${OUT_ANDROID_DIR}/arm64-v8a" "${OUT_ANDROID_DIR}/armeabi-v7a"

echo "==> Compilando extensión Rust + Lua 5.5.1 para Android 64 bits (arm64-v8a)..."
(cd "${RUST_DIR}" && cargo ndk -t arm64-v8a --platform 24 -o "${OUT_ANDROID_DIR}" build)

echo "==> Compilando extensión Rust + Lua 5.5.1 para Android 32 bits (armeabi-v7a)..."
(cd "${RUST_DIR}" && cargo ndk -t armeabi-v7a --platform 24 -o "${OUT_ANDROID_DIR}" build)

ls -lh "${OUT_ANDROID_DIR}/arm64-v8a/libmobile_game_core.so"
ls -lh "${OUT_ANDROID_DIR}/armeabi-v7a/libmobile_game_core.so"
