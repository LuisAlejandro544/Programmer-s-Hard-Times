#!/usr/bin/env bash
# Script de configuración de la firma Debug (.keystore) desde GitHub Secrets.
#
# Propósito:
# - Decodificar el keystore Debug desde `ANDROID_DEBUG_KEYSTORE_BASE64` (si existe en Secrets).
# - Si aún no configuraste Secrets en GitHub, generar un keystore Debug temporal con `keytool`
#   para que la compilación no se detenga.
# - Actualizar `game/godot/export_presets.cfg` y `editor_settings-4.7.tres` con alias y contraseña.

set -euo pipefail

export KEYSTORE_PATH="/tmp/android_debug.keystore"
export KEY_ALIAS="${ANDROID_DEBUG_KEY_ALIAS:-androiddebugkey}"
export STORE_PASS="${ANDROID_DEBUG_KEYSTORE_PASSWORD:-android}"
export KEY_PASS="${ANDROID_DEBUG_KEY_PASSWORD:-${STORE_PASS}}"

if [ -n "${ANDROID_DEBUG_KEYSTORE_BASE64:-}" ]; then
  echo "==> Decodificando keystore Debug desde GitHub Secret..."
  printf '%s' "${ANDROID_DEBUG_KEYSTORE_BASE64}" | base64 --decode > "${KEYSTORE_PATH}"
else
  echo "==> Aviso: No se detectó ANDROID_DEBUG_KEYSTORE_BASE64; generando keystore Debug estándar..."
  rm -f "${KEYSTORE_PATH}"
  keytool -genkeypair -v \
    -keystore "${KEYSTORE_PATH}" \
    -alias "${KEY_ALIAS}" \
    -storepass "${STORE_PASS}" \
    -keypass "${KEY_PASS}" \
    -keyalg RSA \
    -keysize 2048 \
    -validity 10000 \
    -dname "CN=Android Debug,O=Android,C=US"
fi

python3 - <<'PY'
import os
from pathlib import Path

ks_path = os.environ["KEYSTORE_PATH"]
alias = os.environ["KEY_ALIAS"].replace('"', '\\"')
store_pass = os.environ["STORE_PASS"].replace('"', '\\"')

cfg = Path("game/godot/export_presets.cfg")
text = cfg.read_text(encoding="utf-8")
text = text.replace('keystore/debug="/tmp/android_debug.keystore"', f'keystore/debug="{ks_path}"')
text = text.replace('keystore/debug_user="androiddebugkey"', f'keystore/debug_user="{alias}"')
text = text.replace('keystore/debug_password="android"', f'keystore/debug_password="{store_pass}"')
cfg.write_text(text, encoding="utf-8")

ed_cfg = Path.home() / ".config" / "godot" / "editor_settings-4.7.tres"
if ed_cfg.exists():
    ed_text = ed_cfg.read_text(encoding="utf-8")
    ed_text = ed_text.replace('export/android/debug_keystore_user = "androiddebugkey"', f'export/android/debug_keystore_user = "{alias}"')
    ed_text = ed_text.replace('export/android/debug_keystore_pass = "android"', f'export/android/debug_keystore_pass = "{store_pass}"')
    ed_cfg.write_text(ed_text, encoding="utf-8")
PY

echo "Keystore Debug listo en ${KEYSTORE_PATH} (alias: ${KEY_ALIAS})."
