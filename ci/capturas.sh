#!/bin/bash
# Capturas de la ficha del App Store en el simulador (6,9": iPhone 16/17 Pro Max, 1320x2868).
# Uso: ci/capturas.sh <ruta a Scorely.app de simulador> <carpeta de salida>
set -euo pipefail
APP="$1"; OUT="$2"; mkdir -p "$OUT"
UDID=$(xcrun simctl list devices available -j | python3 -c "
import json,sys
d=json.load(sys.stdin)['devices']
c=[x for k,v in d.items() if 'iOS' in k for x in v if 'Pro Max' in x['name']]
print(c[-1]['udid'])")
xcrun simctl boot "$UDID" || true
xcrun simctl bootstatus "$UDID" -b
xcrun simctl status_bar "$UDID" override --time 9:41 --dataNetwork wifi --wifiMode active --wifiBars 3 --cellularMode active --cellularBars 4 --batteryState charged --batteryLevel 100
xcrun simctl install "$UDID" "$APP"
shot() { sleep "$2"; xcrun simctl io "$UDID" screenshot "$OUT/$1.png"; }
# 0. Selector de edición (primera vez)
xcrun simctl launch "$UDID" bet.scorely.app; shot 00-selector 6
xcrun simctl terminate "$UDID" bet.scorely.app
EDS="es-mx es-es pt-br en-us en-gb"
for ED in $EDS; do
  for TAB in 0 1 2 3; do
    xcrun simctl launch "$UDID" bet.scorely.app -edition "$ED" -startTab "$TAB"
    # El servidor puede tardar: espera larga para que carguen escudos y fotos antes de la captura
    if [ "$TAB" = 3 ]; then shot "$ED-$TAB" 4; else shot "$ED-$TAB" 45; fi
    xcrun simctl terminate "$UDID" bet.scorely.app
  done
done
# Funciones nativas (norma 4.2): pantalla del widget «Tus partidos de hoy» y permiso de avisos de gol
for ED in $EDS; do
  xcrun simctl launch "$UDID" bet.scorely.app -edition "$ED" -widgetPreview 1; shot "$ED-widget" 20
  xcrun simctl terminate "$UDID" bet.scorely.app
done
xcrun simctl launch "$UDID" bet.scorely.app -edition es-mx -askPush 1; shot es-mx-avisos 9
xcrun simctl terminate "$UDID" bet.scorely.app || true
# El widget va dentro de la app
ls "$APP/PlugIns" && test -d "$APP/PlugIns/ScorelyWidget.appex"
ls -la "$OUT"
