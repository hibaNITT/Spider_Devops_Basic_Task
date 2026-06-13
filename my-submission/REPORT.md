# My Report — Vault Sweep

Honestly when I looked at the scripts I was scared of the commands 😭..

## 1. Dangerous things I looked for

- Destroy commands like `rm -rf`, `mkfs`, `shutdown`, `reboot`.
- I think these can delete files or stop the computer.
- `rm -rf /` means delete everything.

- Download and run from the internet (`curl` or `wget` piped to `sh` or `bash`).
- This means the script grabs code from the web and runs it right away. It can hide bad code.

- Files anyone can change (world-writable, like `chmod 777`).
- If a file is writable by everyone, bad people or programs can edit it. Then the system might run the bad version.

---

## 2. Why I removed some lines from `.env` files

- Secrets in plain text (`PASSWORD=secret123`, `TOKEN=abc`).
  - I removed these. Secrets should not live in files that get shared. They should be hidden.

- Spaces around equals (`KEY = value`).
  - Parsers can get confused. Better to write `KEY=value`. I think this is cleaner.

- Bad characters in keys (`SERVER-NAME=x`).
  - Keys should use letters, numbers, and underscores.

- Unneeded quotes (`USER="admin"`).
  - Quotes are not needed for these simple values. They make parsing harder.

- Changing system paths (`export PATH=$PATH:/tmp`).
  - That changes how the whole computer finds programs. I removed these lines because it felt unsafe.

---

## 3. Problems I had and how I fixed them

These are the things that gave me trouble. I fixed them like this.

- Problem: The script kept making `.sanitized` files again and again.
  - What happened: The script cleaned `.env` and wrote `.env.sanitized`. Then it saw `.env.sanitized` and cleaned it again. It never stopped.

  - My fix: I told the `find` command to ignore files that end with `.sanitized`. That stopped the loop.

- Problem: Permissions looked different on Windows Git Bash.
  - What happened: The test for world-write permission failed on Git Bash. The letters did not match.
  - My fix: I checked both the letters and the numeric code. Then it worked more often.

- Problem: Asking the user inside a loop froze the prompt.
  - What happened: The script read the files and used them as input. So when it asked for `y/n`, it skipped my keyboard.
  - My fix: I forced the `read` to use the real terminal with `< /dev/tty`. Then the user can type.

---

### Thank you spider team for the task and a great learning journey!!!

