#!/usr/bin/env bash
# Script de exportación de dos APKs Debug separados por arquitectura (64 bits y 32 bits).
#
# Propósito:
# - Importar recursos del proyecto Godot 4.7.2 en modo headless.
# - Exportar `ProgrammersHardTimes-arm64-v8a-debug.apk` (solo 64 bits).
# - Exportar `ProgrammersHardTimes-armeabi-v7a-debug.apk` (solo 32 bits).

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT_DIR="${ROOT_DIR}/game/godot"
APK_OUT_DIR="${ROOT_DIR}/build/apk"

mkdir -p "${APK_OUT_DIR}"

echo "==> Importando recursos en Godot (headless)..."
godot --headless --audio-driver Dummy --path "${GODOT_DIR}" --import || true

echo "==> Exportando APK Debug 64 bits (arm64-v8a)..."
godot --headless --audio-driver Dummy --path "${GODOT_DIR}" \
  --export-debug "Android_arm64" "${APK_OUT_DIR}/ProgrammersHardTimes-arm64-v8a-debug.apk"

echo "==> Exportando APK Debug 32 bits (armeabi-v7a)..."
godot --headless --audio-driver Dummy --path "${GODOT_DIR}" \
  --export-debug "Android_arm32" "${APK_OUT_DIR}/ProgrammersHardTimes-armeabi-v7a-debug.apk"

echo "==> Verificando APKs generados:"
ls -lh "${APK_OUT_DIR}/"
