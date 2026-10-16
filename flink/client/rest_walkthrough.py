import json
import urllib.request

print(json.dumps(json.loads(urllib.request.urlopen("http://jobmanager:8081/overview").read()), indent=2))
print("--- jobs ---")
print(json.dumps(json.loads(urllib.request.urlopen("http://jobmanager:8081/jobs").read()), indent=2))
print("REST is how apps/operators inspect jobs. Submitting is still `flink run` / SQL.")
