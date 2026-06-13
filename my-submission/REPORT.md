# Security Audit Report: Project Vault Sweep

## 1. Dangerous Code Patterns (What We Flagged and Why)

During the security audit of the monorepo, I set up our script to scan for three specific types of red flags in `.sh` files. Here is what we hunted down and why they are dangerous:

* **Destructive Commands (`rm -rf`, `mkfs`, `shutdown`, `reboot`):**
    * *Why:* Commands like `rm -rf /` or `mkfs` can completely erase the entire hard drive or delete critical system files instantly. Unauthorized shutdown or reboot commands can crash the server and take our application offline.
* **Suspicious Piped Downloads (`curl` or `wget` piped into `sh` or `bash`):**
    * *Why:* When a script uses `curl` or `wget` to download something from the internet and immediately runs it through a shell (`| bash`), it is incredibly risky. It executes unreviewed code directly on our server, which is exactly how backdoors or malware get installed.
* **Insecure Permissions (World-Writable Files):**
    * *Why:* A file with world-writable permissions (like `chmod 777`) means absolutely any user or guest process on the machine can edit it. A hacker could easily append malicious code to a world-writable script and wait for the system to run it.

---

## 2. Environment File Audit (Why Specific Lines Were Rejected)

When cleaning up our configuration files, the script evaluated each line of the `.env` files against strict security rules. Here is a breakdown of why certain lines were thrown out:

* **`PASSWORD=secret123` and `TOKEN=abc` (Forbidden Keys):**
    * *Reason:* High-security secrets like passwords, tokens, and api secrets must never be hardcoded into configuration files inside a monorepo where developers might accidentally commit them.
* **`KEY = value` (Spaces Around Equal Sign):**
    * *Reason:* In basic environment configurations, spaces around the `=` sign break standard parsers. It must be strictly written as `KEY=value` with no gaps.
* **`SERVER-NAME=x` (Invalid Characters in Key):**
    * *Reason:* Environment keys are only allowed to use uppercase letters, numbers, and underscores (`[A-Z0-9_]`). Hyphens (`-`) are illegal characters for variable names.
* **`USER="admin"` (Unnecessary Quotes):**
    * *Reason:* The values do not need to be wrapped in double or single quotes. The configuration parser reads the raw characters directly, so we treat unnecessary surrounding quotes as bad syntax.
* **`export PATH=$PATH:/tmp` (System Variable Modification):**
    * *Reason:* Environment files are meant for simple app settings. Any line attempting to modify core system paths like `PATH` is highly dangerous and shouldn't be allowed.

---

## 3. Technical Hurdles & Solutions

Building this script came with a few tricky problems, but I managed to solve each of them through careful troubleshooting:

* **Hurdle 1: The Infinite `.sanitized` File Loop**
    * *The Problem:* Originally, the script looked for any file starting with `.env*`. When it ran, it cleaned `.env` and created `.env.sanitized`. But on the next loop iteration, the script saw `.env.sanitized`, cleaned it *again*, and created `.env.sanitized.sanitized`. This caused an endless loop of file generation.
    * *The Solution:* I fixed the `find` command by adding an explicit rule telling it to ignore anything ending in `.sanitized` using `! -name "*.sanitized"`.
* **Hurdle 2: Git Bash vs. Linux File Permissions**
    * *The Problem:* When testing on Windows Git Bash, the system reads permissions differently than true Linux. Checking just the 9th character (`w`) for world-write access was failing because Git Bash doesn't map NTFS permissions exactly to POSIX layout strings.
    * *The Solution:* I updated the permission check to pull both the letters (`%A`) and the numeric octal code (`%a`). By adding a pattern check for both, the script successfully flags insecure permissions on any platform.
* **Hurdle 3: Prompt Freezing inside a Loop**
    * *The Problem:* When trying to ask the user `Fix it? (y/n)` inside the file reading loop, the script would break. This happened because the script was reading the file itself as the computer's input stream, so it skipped the user's keyboard.
    * *The Solution:* I fixed this by forcing the `read` command to look directly at the actual user terminal screen using the command `< /dev/tty`. This pauses the script and lets the user type their choice perfectly.