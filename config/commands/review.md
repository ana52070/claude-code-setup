---
description: Run a thorough code review on the current changes
---

## Code Review

1. Run `git diff --staged` to see staged changes
2. Run `git diff` to see unstaged changes
3. Review for:
   - **Correctness**: Logic errors, edge cases, null safety
   - **Security**: Hardcoded secrets, injection vulnerabilities, permission issues
   - **Performance**: Unnecessary loops, large payloads, N+1 queries
   - **Style**: Consistency with project conventions, naming, formatting
   - **Testing**: Missing tests, insufficient coverage
4. Output a structured review with:
   - `✅ PASS` or `❌ FAIL` for each category
   - Specific line references for issues found
   - Severity: critical / major / minor / suggestion
5. If critical or major issues found, suggest concrete fixes
