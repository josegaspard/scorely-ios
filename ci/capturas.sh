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
for ED in es-mx pt-br en-us; do
  for TAB in 0 1 2 3; do
    xcrun simctl launch "$UDID" bet.scorely.app -edition "$ED" -startTab "$TAB"
    if [ "$TAB" = 3 ]; then shot "$ED-$TAB" 4; else shot "$ED-$TAB" 22; fi
    xcrun simctl terminate "$UDID" bet.scorely.app
  done
done
ls -la "$OUT"
