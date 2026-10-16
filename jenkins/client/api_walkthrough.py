"""Trigger lecture-pipeline via REST and print lastBuild JSON."""
import json
import os
import urllib.error
import urllib.request

base = os.environ.get("JENKINS_URL", "http://jenkins:8080")
auth = ("admin", "lecture")

def req(url, data=None, headers=None, method="GET"):
    h = headers or {}
    import base64
    token = base64.b64encode(f"{auth[0]}:{auth[1]}".encode()).decode()
    h["Authorization"] = f"Basic {token}"
    r = urllib.request.Request(url, data=data, headers=h, method=method)
    with urllib.request.urlopen(r) as resp:
        return resp.status, resp.read()

status, body = req(f"{base}/crumbIssuer/api/json")
crumb = json.loads(body)
print("crumb field", crumb["crumbRequestField"])
headers = {crumb["crumbRequestField"]: crumb["crumb"]}
try:
    req(
        f"{base}/job/lecture-pipeline/buildWithParameters?FAIL_FLAKY=false",
        data=b"",
        headers=headers,
        method="POST",
    )
    print("queued SUCCESS build")
except urllib.error.HTTPError as e:
    print("queue POST", e.code)

status, body = req(f"{base}/job/lecture-pipeline/lastBuild/api/json?tree=number,result,building,url")
print(body.decode())
print("Jenkinsfile is the pipeline. This HTTP is how another service starts it.")
