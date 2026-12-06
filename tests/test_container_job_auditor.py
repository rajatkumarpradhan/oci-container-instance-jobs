import json
import unittest

from fn.audit.container_job_auditor import (
    audit_job,
    handle,
    validate_container,
    validate_logging,
    validate_shape,
)

GOOD = {
    "shape": {"ocpus": 1, "memory_gb": 4},
    "container": {
        "image_url": "bom.ocir.io/example-namespace/jobs/report-generator:1.0.0",
        "restart_policy": "NEVER",
        "environment_variables": {"OUTPUT_FORMAT": "parquet"},
    },
    "logging": {"log_group": "ci-jobs-log-group", "log_type": "CUSTOM"},
}


class TestShape(unittest.TestCase):
    def test_good(self):
        self.assertEqual(validate_shape(dict(GOOD["shape"])), [])

    def test_ocpu_bounds(self):
        self.assertTrue(validate_shape({"ocpus": 0, "memory_gb": 4}))
        self.assertTrue(validate_shape({"ocpus": 8, "memory_gb": 4}))

    def test_memory_bounds(self):
        self.assertTrue(validate_shape({"ocpus": 1, "memory_gb": 128}))

    def test_memory_per_ocpu(self):
        self.assertTrue(validate_shape({"ocpus": 1, "memory_gb": 32}))

    def test_non_dict(self):
        self.assertTrue(validate_shape(["x"]))


class TestContainer(unittest.TestCase):
    def test_good(self):
        self.assertEqual(validate_container(dict(GOOD["container"])), [])

    def test_non_ocir_image(self):
        self.assertTrue(validate_container({**GOOD["container"], "image_url": "docker.io/library/nginx:latest"}))

    def test_bad_restart_policy(self):
        self.assertTrue(validate_container({**GOOD["container"], "restart_policy": "ALWAYS"}))

    def test_secret_env_var(self):
        c = {**GOOD["container"], "environment_variables": {"DB_PASSWORD": "hunter2"}}
        self.assertTrue(validate_container(c))

    def test_non_string_env(self):
        c = {**GOOD["container"], "environment_variables": {"COUNT": 3}}
        self.assertTrue(validate_container(c))

    def test_non_dict(self):
        self.assertTrue(validate_container(["x"]))


class TestLogging(unittest.TestCase):
    def test_good(self):
        self.assertEqual(validate_logging(dict(GOOD["logging"])), [])

    def test_missing_group(self):
        self.assertTrue(validate_logging({"log_type": "CUSTOM"}))

    def test_wrong_log_type(self):
        self.assertTrue(validate_logging({**GOOD["logging"], "log_type": "SERVICE"}))


class TestAuditAndHandle(unittest.TestCase):
    def test_good_job_passes(self):
        self.assertEqual(audit_job(dict(GOOD)), [])

    def test_missing_sections(self):
        self.assertTrue(audit_job({}))

    def test_handle_good(self):
        out = handle(json.dumps(GOOD))
        self.assertTrue(out["ok"])
        self.assertEqual(out["verdict"], "pass")

    def test_handle_bad(self):
        c = json.loads(json.dumps(GOOD))
        c["container"]["restart_policy"] = "ALWAYS"
        out = handle(json.dumps(c))
        self.assertTrue(out["ok"])
        self.assertEqual(out["verdict"], "fail")

    def test_handle_invalid_json(self):
        self.assertFalse(handle("{oops")["ok"])

    def test_handle_non_object(self):
        self.assertFalse(handle(json.dumps([1]))["ok"])


if __name__ == "__main__":
    unittest.main()
