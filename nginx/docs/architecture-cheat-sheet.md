# Nginx load-balancer cheat sheet

```text
browser / curl / Java
        |
        v
   nginx :18080   (L7 http { upstream lecture; })
        |  pick peer (RR / least_conn / hash / Lua)
        +----> app-1 :8080  also published :18081
        +----> app-2 :8080  also published :18082
        +----> app-3 :8080  also published :18083

   nginx :18090   (L4 stream { } — lab 06 only)
```

```mermaid
flowchart TB
  client[curl_Java_browser]
  client --> nginx[nginx_worker]
  nginx --> u[upstream_lecture]
  u --> a1[app_1]
  u --> a2[app_2]
  u --> a3[app_3]
```

## Algorithms in this kit

| `switch-algo` | Directive | Live tell |
| --- | --- | --- |
| roundrobin | default WRR | 1-2-3-1-2-3 |
| weighted | `weight=3` | app-1 ~60% |
| leastconn | `least_conn` | idle peer while `/slow` holds others |
| iphash | `ip_hash` | all one backend from this laptop |
| hash | `hash $arg_user consistent` | alice vs bob |
| random | `random two least_conn` | noisy spread |
| backup | `backup` + `max_fails` | app-3 after 1 and 2 die |
| split | `split_clients` | ~80/20 canary |
| stream | `stream{}` | port 18090 L4 |
| *(openresty)* | `balancer_by_lua` | `X-User-Id % 3` |

## Teaching correction

**Nginx load balancing is peer selection on a reverse proxy.** It is not Citus sharding and not a Kubernetes Service. OSS has no active health checks. Custom logic needs Lua (OpenResty) or a C module.
