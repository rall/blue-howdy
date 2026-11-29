#!/usr/bin/env python3
"""Add a sigstoreSigned policy for ghcr.io/rall to containers' policy.json."""
import json
import sys

path = sys.argv[1] if len(sys.argv) > 1 else "/etc/containers/policy.json"
with open(path) as f:
    policy = json.load(f)
policy.setdefault("transports", {}).setdefault("docker", {})["ghcr.io/rall"] = [{
    "type": "sigstoreSigned",
    "keyPaths": ["/usr/lib/pki/containers/rall.pub"],
    "signedIdentity": {"type": "matchRepository"},
}]
with open(path, "w") as f:
    json.dump(policy, f, indent=4)
    f.write("\n")
