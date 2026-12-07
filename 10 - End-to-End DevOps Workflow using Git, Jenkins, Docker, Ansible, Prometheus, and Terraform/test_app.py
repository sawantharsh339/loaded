"""
Automated CI/CD Verification & Security Policy Tests (Experiment 10)
SAKEC DevSecOps Lab (CSLOR2VS301) | Student: Yash Waghdhare
Supports: pytest --junitxml=results.xml  OR  python -m unittest test_app.py
"""

import os
import unittest
from pathlib import Path
import urllib.request
import yaml

BASE_DIR = Path(__file__).resolve().parent
APP_URL = os.environ.get("APP_URL", "http://localhost:8085")
LIVE_TEST = os.environ.get("LIVE_TEST", "0").strip() == "1"


class TestDevSecOpsArtifacts(unittest.TestCase):
    """Static build, security header, IaC, and configuration validation checks."""

    def test_index_html_content(self):
        """Verify portfolio index.html contains required identity and pipeline stages."""
        html = (BASE_DIR / "index.html").read_text(encoding="utf-8")
        self.assertIn("Yash Waghdhare", html)
        self.assertIn("DevSecOps", html)
        for tool in ("Git", "Jenkins", "Docker", "Terraform", "Ansible", "Prometheus"):
            self.assertIn(tool, html, f"Missing expected tool section: {tool}")

    def test_dockerfile_hardening(self):
        """Verify Dockerfile pins base image tag and defines a HEALTHCHECK."""
        dockerfile = (BASE_DIR / "Dockerfile").read_text(encoding="utf-8")
        self.assertNotIn(":latest", dockerfile, "Base image must use a pinned tag.")
        self.assertIn("HEALTHCHECK", dockerfile, "Dockerfile must define HEALTHCHECK.")
        self.assertIn("COPY nginx.conf", dockerfile)

    def test_nginx_security_headers_and_metrics(self):
        """Verify nginx.conf enforces defense-in-depth headers and /stub_status."""
        conf = (BASE_DIR / "nginx.conf").read_text(encoding="utf-8")
        self.assertIn("server_tokens off;", conf)
        self.assertIn("Content-Security-Policy", conf)
        self.assertIn("X-Frame-Options", conf)
        self.assertIn("X-Content-Type-Options", conf)
        self.assertIn("location /stub_status", conf)
        self.assertIn("location /healthz", conf)

    def test_yaml_configs_valid(self):
        """Verify Ansible playbook.yml and prometheus.yml parse as valid YAML."""
        playbook = yaml.safe_load((BASE_DIR / "playbook.yml").read_text(encoding="utf-8"))
        self.assertIsInstance(playbook, list)
        self.assertGreater(len(playbook), 0)
        self.assertIn("tasks", playbook[0])

        prom = yaml.safe_load((BASE_DIR / "prometheus.yml").read_text(encoding="utf-8"))
        self.assertIn("global", prom)
        self.assertIn("scrape_configs", prom)


class TestLiveDeployment(unittest.TestCase):
    """Live runtime smoke and security header assertions (enabled via LIVE_TEST=1)."""

    @unittest.skipUnless(LIVE_TEST, "Set LIVE_TEST=1 after deployment to verify live HTTP endpoint.")
    def test_live_http_and_security_headers(self):
        """Verify deployed application returns HTTP 200 OK and required security headers."""
        with urllib.request.urlopen(f"{APP_URL}/healthz", timeout=5) as resp:
            self.assertEqual(resp.status, 200)
            headers = {k.lower(): v for k, v in resp.headers.items()}
            self.assertEqual(headers.get("x-frame-options"), "DENY")
            self.assertEqual(headers.get("x-content-type-options"), "nosniff")
            self.assertIn("content-security-policy", headers)


if __name__ == "__main__":
    unittest.main(verbosity=2)
