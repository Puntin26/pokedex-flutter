#!/usr/bin/env bash
# Hook Stop: si cambio algun .dart, exige formato + analyze + tests en verde.
# exit 0 = puede terminar · exit 2 = bloquea y Claude recibe el error por stderr.
cd "$(dirname "$0")/../.." || exit 0

# Huella de los .dart modificados o nuevos (sin commit). Sin cambios -> nada que verificar.
cambios=$(git status --porcelain -- 'lib/*.dart' 'test/*.dart' 'tool/*.dart' 2>/dev/null)
[ -z "$cambios" ] && exit 0
huella=$( { echo "$cambios"; git diff -- lib test tool; git ls-files --others --exclude-standard -- lib test tool | xargs -r cat; } | sha1sum | cut -d' ' -f1)
marca=".claude/.ultima-verificacion"
[ "$(cat "$marca" 2>/dev/null)" = "$huella" ] && exit 0

# Problemas del entorno (version de Flutter, pub get) no son culpa del codigo: avisar sin bloquear.
if ! salida=$(flutter pub get 2>&1); then
  echo '{"systemMessage":"Hook de pruebas: flutter pub get fallo (¿Flutter 3.50.0 instalado?). No se verifico el codigo."}'
  exit 0
fi

fallo() {
  printf 'VERIFICACION FALLIDA (%s). Corrige la causa raiz (REGLAS.md §H), no parchees ni debilites tests.\n\n%s\n' "$1" "$2" | tail -c 6000 >&2
  exit 2
}
salida=$(dart format --output=none --set-exit-if-changed lib test tool 2>&1) || fallo "dart format" "$salida"
salida=$(flutter analyze 2>&1) || fallo "flutter analyze" "$salida"
salida=$(flutter test 2>&1) || fallo "flutter test" "$salida"

echo "$huella" > "$marca"
exit 0
