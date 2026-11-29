#!/usr/bin/env bash
# Script de instalación de dependencias para compilar "Programmer's Hard Times" en Android.
#
# Propósito:
# - Instalar/verificar Rust 1.100.1 con targets Android (arm64-v8a y armeabi-v7a) y cargo-ndk.
# - Instalar Android NDK, build-tools y platform SDK necesarios vía sdkmanager.
# - Descargar Godot 4.7.2-stable (Linux) y sus export_templates oficiales para Android.
# - Configurar editor_settings-4.7.tres en modo headless para rutas de SDK y JDK 17.

set -euo pipefail

GODOT_VERSION="4.7.2"
GODOT_TAG="${GODOT_VERSION}-stable"
GODOT_TEMPLATE_DIR="${HOME}/.local/share/godot/export_templates/${GODOT_VERSION}.stable"
GODOT_CONFIG_DIR="${HOME}/.config/godot"

echo "==> [1/5] Configurando JDK 17 y Android SDK/NDK..."
if [ -n "${JAVA_HOME_17_X64:-}" ]; then
  export JAVA_HOME="${JAVA_HOME_17_X64}"
elif [ -d "/usr/lib/jvm/java-17-openjdk-amd64" ]; then
  export JAVA_HOME="/usr/lib/jvm/java-17-openjdk-amd64"
fi

if [ -z "${ANDROID_HOME:-}" ]; then
  if [ -d "/usr/local/lib/android/sdk" ]; then
    export ANDROID_HOME="/usr/local/lib/android/sdk"
  else
    export ANDROID_HOME="${HOME}/Android/Sdk"
  fi
fi
export ANDROID_SDK_ROOT="${ANDROID_HOME}"

# Localizar sdkmanager o instalar cmdline-tools si hiciera falta
SDKMANAGER_BIN=""
if command -v sdkmanager >/dev/null 2>&1; then
  SDKMANAGER_BIN="$(command -v sdkmanager)"
elif [ -x "${ANDROID_HOME}/cmdline-tools/latest/bin/sdkmanager" ]; then
  SDKMANAGER_BIN="${ANDROID_HOME}/cmdline-tools/latest/bin/sdkmanager"
fi

if [ -z "${SDKMANAGER_BIN}" ]; then
  mkdir -p "${ANDROID_HOME}/cmdline-tools"
  curl -fsSL "https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip" -o /tmp/cmdline-tools.zip
  unzip -q -o /tmp/cmdline-tools.zip -d "${ANDROID_HOME}/cmdline-tools"
  mv -f "${ANDROID_HOME}/cmdline-tools/cmdline-tools" "${ANDROID_HOME}/cmdline-tools/latest"
  rm -f /tmp/cmdline-tools.zip
  SDKMANAGER_BIN="${ANDROID_HOME}/cmdline-tools/latest/bin/sdkmanager"
fi

yes | "${SDKMANAGER_BIN}" --sdk_root="${ANDROID_HOME}" --licenses >/dev/null || true
"${SDKMANAGER_BIN}" --sdk_root="${ANDROID_HOME}" \
  "platform-tools" \
  "platforms;android-35" \
  "build-tools;35.0.0"

# Reutilizar el NDK preinstalado si existe (evita advertencias entre ANDROID_NDK_HOME y ANDROID_NDK_ROOT)
if [ -n "${ANDROID_NDK_ROOT:-}" ] && [ -d "${ANDROID_NDK_ROOT}" ]; then
  export ANDROID_NDK_HOME="${ANDROID_NDK_ROOT}"
elif [ -n "${ANDROID_NDK_HOME:-}" ] && [ -d "${ANDROID_NDK_HOME}" ]; then
  export ANDROID_NDK_ROOT="${ANDROID_NDK_HOME}"
else
  LATEST_NDK="$(ls -1 "${ANDROID_HOME}/ndk" 2>/dev/null | sort -V | tail -n 1 || true)"
  if [ -z "${LATEST_NDK}" ]; then
    "${SDKMANAGER_BIN}" --sdk_root="${ANDROID_HOME}" "ndk;27.2.12479018"
    LATEST_NDK="27.2.12479018"
  fi
  export ANDROID_NDK_HOME="${ANDROID_HOME}/ndk/${LATEST_NDK}"
  export ANDROID_NDK_ROOT="${ANDROID_NDK_HOME}"
fi

echo "==> [2/5] Instalando Rust 1.100.1, targets Android (64/32 bits) y cargo-ndk..."
if ! command -v rustup >/dev/null 2>&1; then
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --default-toolchain 1.100.1
fi
export PATH="${HOME}/.cargo/bin:${PATH}"

rustup toolchain install 1.100.1
rustup default 1.100.1
rustup target add aarch64-linux-android armv7-linux-androideabi

if ! command -v cargo-ndk >/dev/null 2>&1; then
  cargo install cargo-ndk --locked
fi

echo "==> [3/5] Descargando Godot ${GODOT_TAG} (Linux x86_64)..."
if ! command -v godot >/dev/null 2>&1; then
  curl -fsSL "https://github.com/godotengine/godot-builds/releases/download/${GODOT_TAG}/Godot_v${GODOT_TAG}_linux.x86_64.zip" -o /tmp/godot.zip
  unzip -q -o /tmp/godot.zip -d /tmp/godot_bin
  sudo mv -f "/tmp/godot_bin/Godot_v${GODOT_TAG}_linux.x86_64" /usr/local/bin/godot
  sudo chmod +x /usr/local/bin/godot
  rm -rf /tmp/godot.zip /tmp/godot_bin
fi

echo "==> [4/5] Descargando Export Templates de Godot ${GODOT_TAG}..."
if [ ! -f "${GODOT_TEMPLATE_DIR}/android_debug.apk" ]; then
  mkdir -p "${GODOT_TEMPLATE_DIR}"
  curl -fsSL "https://github.com/godotengine/godot-builds/releases/download/${GODOT_TAG}/Godot_v${GODOT_TAG}_export_templates.tpz" -o /tmp/templates.tpz
  unzip -q -o /tmp/templates.tpz -d /tmp/godot_templates
  cp -rf /tmp/godot_templates/templates/* "${GODOT_TEMPLATE_DIR}/"
  rm -rf /tmp/templates.tpz /tmp/godot_templates
fi

echo "==> [5/5] Escribiendo configuración headless de Godot (${GODOT_CONFIG_DIR})..."
mkdir -p "${GODOT_CONFIG_DIR}"
cat > "${GODOT_CONFIG_DIR}/editor_settings-4.7.tres" <<EOF
[gd_resource type="EditorSettings" format=3]

[resource]
export/android/android_sdk_path = "${ANDROID_HOME}"
export/android/java_sdk_path = "${JAVA_HOME:-/usr/lib/jvm/java-17-openjdk-amd64}"
export/android/debug_keystore = "/tmp/android_debug.keystore"
export/android/debug_keystore_user = "${ANDROID_DEBUG_KEY_ALIAS:-androiddebugkey}"
export/android/debug_keystore_pass = "${ANDROID_DEBUG_KEYSTORE_PASSWORD:-android}"
EOF

if [ -n "${GITHUB_ENV:-}" ]; then
  echo "ANDROID_HOME=${ANDROID_HOME}" >> "${GITHUB_ENV}"
  echo "ANDROID_SDK_ROOT=${ANDROID_HOME}" >> "${GITHUB_ENV}"
  echo "ANDROID_NDK_HOME=${ANDROID_NDK_HOME}" >> "${GITHUB_ENV}"
  echo "ANDROID_NDK_ROOT=${ANDROID_NDK_ROOT}" >> "${GITHUB_ENV}"
  echo "JAVA_HOME=${JAVA_HOME:-/usr/lib/jvm/java-17-openjdk-amd64}" >> "${GITHUB_ENV}"
  echo "${HOME}/.cargo/bin" >> "${GITHUB_PATH}"
fi

echo "Dependencias instaladas correctamente."
