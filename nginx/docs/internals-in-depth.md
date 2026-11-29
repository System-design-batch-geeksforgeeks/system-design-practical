# Internals in depth — Nginx load balancing

Nginx is an **evented reverse proxy**, not a second copy of your app. The interesting structures are **workers, the upstream peer set, and how a peer is chosen**.

## 1. Process model

- **Master:** reads config, opens listen sockets, starts workers, handles `reload` (`nginx -s reload` = `SIGHUP`). Reload: new workers, old workers drain.
- **Workers:** `worker_processes 1` in this kit. Each worker is a process with an event loop (`epoll` on Linux, `kqueue` on macOS/BSD).
- There is **no cluster leader election**. One machine, one master. HA is “two Nginx boxes + DNS/keepalived” (explain, do not demo).

A connection is accepted by one worker. That worker runs the whole request: SSL (not in this kit), `location` match, `proxy_pass`, upstream pick, stream bytes.

## 2. Upstream peer data structure (OSS)

`upstream lecture { zone lecture_up 64k; server ... }`

- **`server` lines** become an array of **peers** (`ngx_http_upstream_rr_peer_t`): sockaddr, weight, effective_weight, current_weight, max_fails, fail_timeout, conns, down flag, backup flag.
- **`zone`** puts that runtime state in **shared memory** so workers can see the same fail counters. Without `zone`, much of the peer state is per-worker.
- **Backup peers** sit on a second list; they are considered only when the primary list has no usable peer.

`max_fails` / `fail_timeout`: after N failed tries, `peer->checked` + down until the timeout. This is **passive**. Nobody GETs `/health` in a loop in OSS.

## 3. Smooth weighted round-robin (default)

Not a queue of “A A A B C”. Nginx’s WRR (the well-known smooth algorithm):

For each pick:

1. For every peer: `current_weight += effective_weight`
2. Choose the peer with the largest `current_weight`
3. `current_weight -= total_effective_weight`

Equal weights + one worker ⇒ visible `app-1, app-2, app-3, app-1, ...`.  
`weight=3` on app-1 ⇒ app-1 wins more steps, **interleaved**, not a burst of three.

`effective_weight` is lowered when a peer is failing and climbs back (slow start after failure).

## 4. least_conn

Among peers that are not down, pick the minimum of `conns / weight` (then WRR as a tie-break). `conns` is incremented when a request is assigned and decremented when the upstream connection finishes. That is why **holding** `/slow` changes the next pick.

`least_time` (average latency) is Plus. `random two least_conn` is OSS: pick two peers at random, then take the least_conn of those two (power of two choices — O(1) and good enough at scale).

## 5. ip_hash and hash

- **ip_hash:** hash of the client address Nginx sees (`$remote_addr`, IPv4 historically used /24 in old versions). Modulo across the **alive** peer list. Adding/removing a peer reshuffles many clients.
- **hash $variable:** you supply the key (`$arg_user`, `$cookie_jsessionid`, `$http_x_user_id`). Still Nginx’s hash implementation.
- **`consistent`:** ketama-style continuum so **most** keys stay on the same peer when the set changes.

Neither runs your Python function.

## 6. Request path through proxy

1. `ngx_http_handler` → `proxy` module
2. Get a **peer** (algorithm above)
3. Connect or reuse keepalive (we do not enable `keepalive N` on the upstream in this kit — each request is typically a new connection to the app, which makes `conns` easy to see)
4. Send request; read response
5. On error matching `proxy_next_upstream`, mark fail, pick another peer, **retry**

`upstream_addr` in the access log is the proof of which peer was used.

## 7. Custom algorithms

The OSS balancer is **compiled C**. Plug-in points:

| Mechanism | What you write |
| --- | --- |
| `hash $myvar` | Nginx variable (map, auth, cookie) |
| OpenResty `balancer_by_lua_block` | Lua: `ngx.balancer.set_current_peer(host, port)` |
| C module | `ngx_http_upstream_init_*` / `get_peer` |

Lua in this kit: integer `X-User-Id % 3`. That is a real custom balancer, on OpenResty, not on `nginx:alpine`.

## 8. L4 vs L7

`http { }` parses HTTP. `stream { }` copies TCP/UDP. Same WRR/least_conn/hash ideas exist in `stream` upstream, without headers.

## 9. Honest mapping

You can reload config, stop a container, watch `upstream_addr`, run Lua. You cannot show Anycast, Maglev, Plus dashboards, or multi-AZ failover. Treat the peer struct as real; treat the scale as fake.
