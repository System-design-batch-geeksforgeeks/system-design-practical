# Developer guide — Nginx (perspective 3)

You do not import an Nginx client library. You send **HTTP** to the listener. Python `urllib` / Java `HttpClient` are the API.

Inside Docker: `http://nginx/`  
From the host: `http://localhost:18080/`  
Direct to an app (debug): `http://localhost:18081/` …

## What you get back

| You send | You get |
| --- | --- |
| `GET /` | JSON `server`, `hits`, `path` from **one** backend |
| 12 GETs, round_robin | rotating `server` values |
| `GET /?user=alice` after `switch-algo hash` | same `server` for alice |
| `GET /` with `X-User-Id` on OpenResty | backend `(id % 3)` |
| Write to a down peer | 502, or a retry to another peer if `proxy_next_upstream` matches |

There is no `RecordMetadata.partition`. The receipt is the JSON body + `X-Backend` header.

## Walkthroughs

```powershell
.\scripts\run-client.ps1 -Demo hit
.\scripts\run-client.ps1 -Demo hit -Lang java
.\scripts\run-client.ps1 -Demo hash
.\scripts\run-client.ps1 -Demo leastconn
.\scripts\run-client.ps1 -Demo custom
```

```bash
./scripts/run-client.sh hit
./scripts/run-client.sh hit java
./scripts/run-client.sh hash
./scripts/run-client.sh leastconn
./scripts/run-client.sh custom
```

## Minimal Java

```java
HttpClient http = HttpClient.newHttpClient();
HttpResponse<String> res = http.send(
    HttpRequest.newBuilder(URI.create("http://nginx/")).GET().build(),
    HttpResponse.BodyHandlers.ofString());
// parse "server":"app-2" from res.body()
```

## Browser live demo

http://localhost:18080/demo/ — click **Hit 12 times** with the projector on. Switch algorithms in a second window and click again.
