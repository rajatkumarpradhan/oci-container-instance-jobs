"""Container instance job auditor (dependency-free).

Checks a container job configuration document (JSON) against batch guardrails:
OCIR image URL, resource limits within small-shape bounds, restart policy
suited to batch, environment variables free of plaintext secrets, logging
wired. Runs offline; input shape:

  {"shape": {"ocpus": 1, "memory_gb": 4},
   "container": {"image_url": "bom.ocir.io/ns/repo:tag",
                 "restart_policy": "NEVER",
                 "environment_variables": {"KEY": "value"}},
   "logging": {"log_group": "ci-jobs-log-group", "log_type": "CUSTOM"}}

NOTE: this tool does not call OCI. The bundled sample is simulated,
hand-written data, clearly labeled.
"""

import json
import re
import sys

OCIR_RE = re.compile(r"^[a-z]{3}\.ocir\.io/[a-z0-9][a-z0-9-]*/[a-z0-9/_-]+:[a-z0-9._-]+$")
SECRET_HINTS = ("password", "secret", "token", "apikey", "api_key", "private_key")
VALID_RESTART = ("NEVER", "ON_FAILURE")


def validate_shape(shape):
    """Return problems with the shape block."""
    if not isinstance(shape, dict):
        return ["shape must be a JSON object"]
    problems = []
    ocpus = shape.get("ocpus")
    mem = shape.get("memory_gb")
    if isinstance(ocpus, bool) or not isinstance(ocpus, (int, float)) or ocpus < 1 or ocpus > 4:
        problems.append("ocpus must be 1-4 for small batch jobs")
    if isinstance(mem, bool) or not isinstance(mem, (int, float)) or mem < 1 or mem > 64:
        problems.append("memory_gb must be 1-64")
    if isinstance(ocpus, (int, float)) and isinstance(mem, (int, float)) and mem > ocpus * 16:
        problems.append("memory_gb must stay within 16 GB per OCPU")
    return problems


def validate_container(container):
    """Return problems with the container block."""
    if not isinstance(container, dict):
        return ["container must be a JSON object"]
    problems = []
    image = container.get("image_url")
    if not isinstance(image, str) or not OCIR_RE.match(image):
        problems.append("image_url must be an OCIR path like bom.ocir.io/ns/repo:tag")
    if container.get("restart_policy") not in VALID_RESTART:
        problems.append("restart_policy must be one of %s" % (VALID_RESTART,))
    env = container.get("environment_variables", {})
    if not isinstance(env, dict):
        problems.append("environment_variables must be an object")
    else:
        for key, value in env.items():
            low = str(key).lower()
            if any(h in low for h in SECRET_HINTS):
                problems.append("environment variable %r looks like a secret; use Vault" % key)
            if not isinstance(value, str):
                problems.append("environment variable %r must be a string" % key)
    return problems


def validate_logging(logging_cfg):
    """Return problems with the logging block."""
    if not isinstance(logging_cfg, dict):
        return ["logging must be a JSON object"]
    problems = []
    if not logging_cfg.get("log_group"):
        problems.append("a log group must be configured")
    if logging_cfg.get("log_type") != "CUSTOM":
        problems.append("job log must be a CUSTOM log")
    return problems


def audit_job(job):
    """Audit a parsed job document and return a list of findings."""
    findings = []
    findings.extend(validate_shape(job.get("shape", {})))
    findings.extend(validate_container(job.get("container", {})))
    findings.extend(validate_logging(job.get("logging", {})))
    return findings


def handle(raw):
    """Entry point: raw JSON job -> result dict."""
    try:
        job = json.loads(raw)
    except (TypeError, ValueError):
        return {"ok": False, "error": "invalid JSON"}
    if not isinstance(job, dict):
        return {"ok": False, "error": "job must be a JSON object"}
    findings = audit_job(job)
    return {
        "ok": True,
        "verdict": "pass" if not findings else "fail",
        "findings": findings,
    }


if __name__ == "__main__":
    data = sys.stdin.read()
    print(json.dumps(handle(data), indent=2, sort_keys=True))
