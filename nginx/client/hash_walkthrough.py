"""Same ?user= should stick when upstream uses hash $arg_user consistent."""
import json
import os
import urllib.request
from collections import Counter

base = os.environ.get("NGINX_URL", "http://nginx").rstrip("/")


def get(user):
    with urllib.request.urlopen(base + "/?user=" + user, timeout=8) as r:
        return json.loads(r.read().decode())["server"]


for user in ("alice", "bob", "carol"):
    c = Counter(get(user) for _ in range(8))
    print(user, dict(c))
print("Switch to hash first: ./scripts/switch-algo.sh hash")
print("alice vs bob are keys, not IPs. ip_hash from one laptop cannot show this spread.")
