"""Host-side developer walkthrough: kubectl is the API."""
import subprocess
import sys

def run(args):
    print("+", " ".join(args))
    subprocess.check_call(args)


run(["kubectl", "get", "nodes", "-o", "wide"])
run(["kubectl", "-n", "lecture", "get", "deploy,rs,pods,svc", "-o", "wide"])
print("End-user HTTP: http://localhost:30080")
print("Desired state is YAML. kubectl apply is reconciliation, not SSH.")
sys.exit(0)
