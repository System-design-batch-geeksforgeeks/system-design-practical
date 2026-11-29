"""OpenResty custom: X-User-Id % 3 picks the peer. Missing header → app-1."""
import json
import os
import urllib.request

base = os.environ.get("NGINX_URL", "http://nginx").rstrip("/")


def get(uid=None):
    req = urllib.request.Request(base + "/")
    if uid is not None:
        req.add_header("X-User-Id", str(uid))
    with urllib.request.urlopen(req, timeout=8) as r:
        return json.loads(r.read().decode())["server"]


print("no header", get(None))
for uid in (0, 1, 2, 3, 4, 6):
    a, b = get(uid), get(uid)
    print(f"X-User-Id={uid}  {a}  {b}  same={a == b}")
print("0 and 3 map to the same backend (mod 3). This logic is Lua, not ip_hash.")
print("Need OpenResty: ./scripts/cluster-up-openresty.sh")
