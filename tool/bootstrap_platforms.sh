#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
command -v flutter >/dev/null || { echo "Flutter não encontrado no PATH."; exit 1; }
TMP="$(mktemp -d)"
cp pubspec.yaml "$TMP/pubspec.yaml"
cp analysis_options.yaml "$TMP/analysis_options.yaml"
cp -R lib "$TMP/lib"
cp -R assets "$TMP/assets"
if [ -d test ]; then cp -R test "$TMP/test"; fi
flutter create --project-name techlab_academy --org com.victorams12 --platforms=android,ios,web,windows,linux,macos .
rm -rf lib assets test
cp "$TMP/pubspec.yaml" pubspec.yaml
cp "$TMP/analysis_options.yaml" analysis_options.yaml
cp -R "$TMP/lib" lib
cp -R "$TMP/assets" assets
if [ -d "$TMP/test" ]; then cp -R "$TMP/test" test; fi
rm -rf "$TMP"
flutter pub get
echo "Plataformas geradas e dependências resolvidas."
