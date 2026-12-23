#!/usr/bin/env bash
# Builds the Flutter web client on Vercel. Requires API_BASE_URL env var,
# e.g. https://your-backend.vercel.app/api
set -euo pipefail

if ! command -v flutter >/dev/null 2>&1; then
  echo "Installing Flutter SDK..."
  git clone --depth 1 -b stable https://github.com/flutter/flutter.git "$HOME/flutter"
  export PATH="$HOME/flutter/bin:$PATH"
fi

flutter config --no-analytics >/dev/null 2>&1 || true
flutter precache --web
flutter pub get

: "${API_BASE_URL:?Set the API_BASE_URL environment variable (e.g. https://api.example.com/api)}"
flutter build web --release --dart-define=API_BASE_URL="$API_BASE_URL"
