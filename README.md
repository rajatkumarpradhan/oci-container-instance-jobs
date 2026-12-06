# oci-container-instance-jobs

Batch jobs on **OCI Container Instances**: a container instance runs a
short-lived job image from **OCIR** in a private subnet, writes to a **Logging**
log group, runs under least-privilege IAM resource principals, and is watched
by a Monitoring alarm on memory pressure. Plus a dependency-free Python
auditor that checks a container job configuration JSON against batch
guardrails.

## Deployment status (read this first)

Nothing in this repo has been applied to a live OCI tenancy. What has actually
run, in CI and locally:

- 25 Python unit + hygiene tests (`python -m unittest discover -s tests`)
- `terraform fmt -check -recursive`, `init -backend=false`, `validate`
- 8 offline `terraform test` runs against a mocked provider (no cloud calls)

The Python auditor runs offline against JSON documents. The bundled
`fn/sample_container_job.json` is a SIMULATED, hand-written sample, clearly
labeled as such. Real deployment waits on tenancy credentials and explicit
approval; see the bottom of this README.

## Architecture

```
OCIR image (batch job) -> Container Instance (E4 Flex, 1 OCPU / 4 GB)
                                | private subnet, no public IP
                                | resource principal -> Logging (custom log)
                                v
                Monitoring alarm (memory > 90%) -> ONS topic -> email
```

| Module | Resources |
|---|---|
| `network` | VCN + private subnet (no public IPs) |
| `registry` | OCIR container repository for the job image |
| `container_jobs` | container instance, restart policy NEVER, resource limits |
| `logging` | log group + custom log for job output |
| `iam` | dynamic group (resource principals) + scoped policy |
| `monitoring` | ONS topic + CRITICAL alarm on MemoryUtilization |

## Python tool: container job auditor

`fn/audit/container_job_auditor.py` validates a job document: OCIR image URL,
resource limits within small-shape bounds, restart policy suited to batch,
environment variables free of plaintext secrets, logging wired. Pure standard
library, no OCI SDK.

```sh
python fn/audit/container_job_auditor.py < fn/sample_container_job.json
```

## CI

GitHub Actions (`.github/workflows/ci.yml`) runs the Python test matrix
(3.10-3.12) and the Terraform gates above. Everything runs with no cloud
credentials.

## Real deployment path (not done yet)

1. Build and push the batch image to the OCIR repo, note the digest.
2. Fill `terraform/environments/dev/terraform.tfvars` from `.example` (never commit it).
3. `terraform -chdir=terraform/environments/dev init && apply` with your own tenancy.
4. Only after a verified `apply` may anyone claim this is deployed. No Oracle
   confidential code or customer data is used anywhere in this repo.
