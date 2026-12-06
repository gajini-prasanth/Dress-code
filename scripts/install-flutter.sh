#!/usr/bin/env bash
set -euo pipefail

FLUTTER_VERSION="${FLUTTER_VERSION:-3.29.3}"
INSTALL_DIR="$HOME/flutter"

if [ ! -x "$INSTALL_DIR/bin/flutter" ]; then
  git clone --depth 1 --branch "$FLUTTER_VERSION" https://github.com/flutter/flutter.git "$INSTALL_DIR"
fi

export PATH="$INSTALL_DIR/bin:$PATH"
flutter --version
