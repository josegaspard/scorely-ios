#!/usr/bin/env python3
"""App Store Connect API para el flujo de TestFlight de Scorely.

  asc.py comprobar          -> la clave funciona, el bundle id existe (lo registra si no) y la app existe en App Store Connect
  asc.py testflight <build> -> espera a que Apple procese ese build y lo deja en el grupo interno «Equipo Scorely»
                               (crea el grupo si no existe; añade TESTER_EMAIL si se define)

Variables: KEY_ID, ISSUER, y la clave en ~/.appstoreconnect/private_keys/AuthKey_<KEY_ID>.p8
"""
import json, os, sys, time, urllib.request, urllib.error
from pathlib import Path
import jwt

BUNDLE = "bet.scorely.app"
WIDGET = "bet.scorely.app.widget"
# Capacidades que usa la app (avisos, Universal Links, App Group con el widget) y el widget
CAPS = {BUNDLE: ["PUSH_NOTIFICATIONS", "ASSOCIATED_DOMAINS", "APP_GROUPS"], WIDGET: ["APP_GROUPS"]}
API = "https://api.appstoreconnect.apple.com/v1"
KEY_ID, ISSUER = os.environ["KEY_ID"], os.environ["ISSUER"]
P8 = (Path.home() / ".appstoreconnect/private_keys" / f"AuthKey_{KEY_ID}.p8").read_text()


def token():
    now = int(time.time())
    return jwt.encode({"iss": ISSUER, "iat": now, "exp": now + 1100, "aud": "appstoreconnect-v1"},
                      P8, algorithm="ES256", headers={"kid": KEY_ID, "typ": "JWT"})


def call(method, path, body=None, ok=()):
    req = urllib.request.Request(API + path, method=method,
                                 data=json.dumps(body).encode() if body else None,
                                 headers={"Authorization": f"Bearer {token()}", "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            raw = r.read()
            return json.loads(raw) if raw else {}
    except urllib.error.HTTPError as e:
        if e.code in ok:
            return {}
        sys.exit(f"App Store Connect {method} {path} -> {e.code}: {e.read().decode()[:800]}")


def app_id():
    apps = call("GET", f"/apps?filter[bundleId]={BUNDLE}")["data"]
    return apps[0]["id"] if apps else None


def bundle(identifier, name):
    ids = call("GET", f"/bundleIds?filter[identifier]={identifier}")["data"]
    exact = [b for b in ids if b["attributes"]["identifier"] == identifier]
    if exact:
        print(f"Bundle ID {identifier}: OK")
        return exact[0]["id"]
    b = call("POST", "/bundleIds", {"data": {"type": "bundleIds", "attributes": {
        "identifier": identifier, "name": name, "platform": "IOS"}}})["data"]
    print(f"Bundle ID {identifier} registrado en la cuenta.")
    return b["id"]


def comprobar():
    for identifier, name in ((BUNDLE, "Scorely"), (WIDGET, "Scorely Widget")):
        bid = bundle(identifier, name)
        for cap in CAPS[identifier]:
            # 409 = ya estaba activada
            call("POST", "/bundleIdCapabilities", {"data": {"type": "bundleIdCapabilities", "attributes": {"capabilityType": cap},
                 "relationships": {"bundleId": {"data": {"type": "bundleIds", "id": bid}}}}}, ok=(409,))
        print(f"  capacidades {', '.join(CAPS[identifier])}: OK")
    aid = app_id()
    if not aid:
        sys.exit(f"La app {BUNDLE} no existe todavía en App Store Connect. Créala en "
                 "https://appstoreconnect.apple.com/apps > «+» > Nueva app (iOS, nombre Scorely, "
                 f"bundle ID {BUNDLE}, SKU scorely-ios) y vuelve a lanzar este flujo.")
    print(f"App en App Store Connect: OK (id {aid})")


def testflight(version):
    aid = app_id()
    build = None
    for _ in range(80):  # hasta ~40 min
        data = call("GET", f"/builds?filter[app]={aid}&filter[version]={version}&limit=1")["data"]
        if data:
            build = data[0]
            state = build["attributes"]["processingState"]
            print("Build", version, "->", state, flush=True)
            if state == "VALID":
                break
            if state in ("FAILED", "INVALID"):
                sys.exit(f"Apple rechazó el procesado del build {version}: {state}")
        else:
            print("Esperando a que aparezca el build", version, flush=True)
        time.sleep(30)
    else:
        sys.exit("El build no terminó de procesarse en 40 min; mira App Store Connect > TestFlight.")

    if build["attributes"].get("usesNonExemptEncryption") is None:
        call("PATCH", f"/builds/{build['id']}", {"data": {"type": "builds", "id": build["id"],
                                                         "attributes": {"usesNonExemptEncryption": False}}})

    groups = call("GET", f"/apps/{aid}/betaGroups")["data"]
    group = next((g for g in groups if g["attributes"].get("isInternalGroup")), None)
    if not group:
        group = call("POST", "/betaGroups", {"data": {"type": "betaGroups", "attributes": {
            "name": "Equipo Scorely", "isInternalGroup": True, "hasAccessToAllBuilds": True},
            "relationships": {"app": {"data": {"type": "apps", "id": aid}}}}})["data"]
        print("Grupo interno «Equipo Scorely» creado (recibe todos los builds).")
    if not group["attributes"].get("hasAccessToAllBuilds"):
        call("POST", f"/betaGroups/{group['id']}/relationships/builds",
             {"data": [{"type": "builds", "id": build["id"]}]})

    email = os.environ.get("TESTER_EMAIL", "").strip()
    if email:
        testers = call("GET", f"/betaTesters?filter[email]={email}&filter[apps]={aid}")["data"]
        if not testers:
            call("POST", "/betaTesters", {"data": {"type": "betaTesters", "attributes": {"email": email},
                                                   "relationships": {"betaGroups": {"data": [{"type": "betaGroups", "id": group["id"]}]}}}})
            print(f"{email} añadido al grupo interno: le llega la invitación de TestFlight.")
    print(f"Build {version} listo en TestFlight (grupo interno «{group['attributes']['name']}»).")


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else ""
    if cmd == "comprobar":
        comprobar()
    elif cmd == "testflight":
        testflight(sys.argv[2])
    else:
        sys.exit(__doc__)
