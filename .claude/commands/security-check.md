---
description: Scan the codebase for security issues and secrets exposure
---

## Security Check

1. Check `.gitignore` exists and contains: `.env`, `.env.*`, `node_modules/`, `*.key`, `*.pem`, `secrets.*`
2. Search for potential hardcoded secrets:
   - API keys / tokens (`sk-`, `ghp_`, `api_key`, etc.)
   - Passwords and connection strings
   - Private keys (`-----BEGIN`)
   - AWS/GCP/Azure credentials
3. Check `.env` file is NOT committed (run `git ls-files .env`)
4. Run `git diff --staged` and inspect for any secrets in staged changes
5. Report findings with:
   - `🔴 CRITICAL`: Secrets exposed (immediate action needed)
   - `🟡 WARNING`: Missing security files or configs
   - `🟢 INFO`: Minor suggestions
