# Copilot Safety Rules for Secrets

Reference policy: `.ai-policy.json`

Never open, read, search, parse, print, quote, summarize, or transform any file matching:
- `.env.local`
- `*.env.local`

Never run terminal commands that expose those files, including (but not limited to):
- `cat`, `less`, `head`, `tail`, `grep`, `rg`, `sed`, `awk` against those paths
- archive/export commands that include those files in output

If a task appears to require values from those files, ask the user to provide only the specific non-secret values needed, or instruct the user to run the command locally and share redacted output.

Treat these files as strictly non-accessible secrets.
