# Vault Sweep — A DevOps & Security Exploration

Welcome to Vault Sweep! This project was made to explore a new domain - DevOps

While bash scripting and system commands can look intimidating at first, this project breaks down how to audit dangerous system activities, secure environments, and fix real-world automation bugs.

For a detailed technical breakdown of the findings, please refer to the Report.md file included in this repository.

---

## 1. Automated Security Auditing
The core of this project is scanning scripts for risky commands that threaten system stability and security:
* **System Destructors:** Catching commands like `rm -rf /` (delete everything), `mkfs`, `shutdown`, and `reboot`[cite: 1].
* **Blind Injections:** Identifying risky `curl` or `wget` commands piped directly into `sh` or `bash` without verification[cite: 1].
* **Over-privileged Files:** Locating dangerous world-writable files (`chmod 777`) that could allow unauthorized privilege escalation[cite: 1].

---

## 2. Configuration & Secret Management (.env)
A massive part of DevOps is maintaining a clean environment. Rules were built to sanitize `.env` files by fixing:
* **Hardcoded Secrets:** Removing exposed `PASSWORD` and `TOKEN` strings to keep them out of source control[cite: 1].
* **Syntax Strictness:** Standardizing `KEY=value` formatting by stripping out confusing whitespace and redundant quotes[cite: 1].
* **Path Pollution:** Removing unsafe alterations to global system paths like `export PATH=$PATH:/tmp`[cite: 1].

---

## 3. DevOps Troubleshooting (Bugs Fixed)
Automation rarely goes smoothly on the first try. Here are the pipeline and scripting hurdles that were overcome:
* **The Infinite Loop:** Fixed a bug where the script continuously cleaned its own `.sanitized` output files by teaching the `find` command an exclusion rule[cite: 1].
* **Cross-Platform Flaws:** Solved permission check failures on Windows Git Bash by validating both symbolic letters and numeric octal codes[cite: 1].
* **Interactive Hangs:** Fixed a loop that froze while waiting for a `y/n` prompt by forcing the `read` command to attach directly to the terminal via `< /dev/tty`[cite: 1].

---
