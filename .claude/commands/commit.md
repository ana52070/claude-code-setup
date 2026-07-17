---
description: Create a well-structured commit with conventional commit format
---

## Smart Commit

1. Run `git diff --staged` to see staged changes
2. If nothing is staged, run `git status` and show unstaged changes, then ask user what to include
3. Draft a commit message using Conventional Commits format:
   - `feat:`       - New feature
   - `fix:`        - Bug fix
   - `docs:`       - Documentation
   - `refactor:`   - Code restructuring
   - `perf:`       - Performance improvement
   - `test:`       - Adding/fixing tests
   - `chore:`      - Maintenance tasks
4. Keep subject line under 72 characters
5. Add bullet points in the body explaining what changed and why
6. Present the draft to the user for approval before committing
