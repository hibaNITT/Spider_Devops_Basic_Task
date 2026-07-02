Milestone 1 Write-Up: Threat Detection & Verification
What We Did
Refactored Loop Structure: We corrected a loop closure bug in vault_sweep.sh where the permission-checking code was accidentally orphaned outside the while read file scanner.

Standardized Alert Logging: We unified the alert formatting to strict [WARN] and [FIX] string formats matching your specification rules, complete with active, dynamically computed runtime timestamps (YYYY-MM-DD HH:MM:SS).

Overcame Terminal History Expansion: We troubleshot a Git Bash environment error (event not found) caused by using exclamation marks (#!) inside double-quotes, resolving it by leveraging single-quotes to protect the string characters from the shell interpreter.

Isolated Sandbox Auditing: We built a dedicated, controlled test suite (./devops_test_sandbox) containing a baseline safe file, a destructive pattern script (rm -rf /), a dangerous piped download execution vector, and a hidden world-writable payload script (.hidden_threat.sh) to safely confirm our pattern-matching rules work flawlessly.
