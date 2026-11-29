"""Hold two slow requests, then issue fast ones — least_conn should prefer the idle peer."""
import json
import os
import threading
import time
import urllib.request
from collections import Counter

base = os.environ.get("NGINX_URL", "http://nginx").rstrip("/")


def get(path):
    with urllib.request.urlopen(base + path, timeout=20) as r:
        return json.loads(r.read().decode())


print("starting 2 slow /slow?ms=4000 requests...")
slow = []


def hold():
    try:
        slow.append(get("/slow?ms=4000")["server"])
    except Exception as e:
        slow.append("ERR:" + type(e).__name__)


t1, t2 = threading.Thread(target=hold), threading.Thread(target=hold)
t1.start()
t2.start()
time.sleep(0.4)
fast = Counter()
for _ in range(9):
    fast[get("/")["server"]] += 1
t1.join()
t2.join()
print("slow occupied", slow)
print("fast counts while those were in flight", dict(fast))
print("Expect the idle backend to win most fast hits under least_conn (switch-algo leastconn first).")
