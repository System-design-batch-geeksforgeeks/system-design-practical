"""Hit the load balancer and print which backend answered."""
import json
import os
import urllib.request
from collections import Counter

base = os.environ.get("NGINX_URL", "http://nginx").rstrip("/")


def get(path="/"):
    with urllib.request.urlopen(base + path, timeout=8) as r:
        return json.loads(r.read().decode())


c = Counter()
for i in range(15):
    body = get("/")
    c[body["server"]] += 1
    print(f"{i:02d}  {body['server']}  hits_on_that_process={body['hits']}")
print("counts", dict(c))
print("JSON.server is the app identity. Nginx chose the peer; the app did not.")
