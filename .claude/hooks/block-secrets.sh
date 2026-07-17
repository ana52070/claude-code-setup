#!/usr/bin/env bash
# PreToolUse hook: block access to sensitive files
# Exit code 2 = block operation and feed stderr to Claude
# Exit code 0 = allow

SENSITIVE_PATTERNS=(
  ".env"
  ".env.local"
  ".env.production"
  "secrets.json"
  "secrets.yaml"
  "id_rsa"
  "id_ed25519"
  "*.key"
  "*.pem"
  "credentials.json"
)

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | python3 -c "import json,sys; d=json.load(sys.stdin); print((d.get('tool_input',{}) or {}).get('file_path','') or (d.get('tool_input',{}) or {}).get('path',''))" 2>/dev/null)

if [ -z "$FILE_PATH" ]; then
  exit 0
fi

for pattern in "${SENSITIVE_PATTERNS[@]}"; do
  if [[ "$FILE_PATH" == $pattern ]] || [[ "$FILE_PATH" == *"/$pattern" ]] || [[ "$FILE_PATH" == *"$pattern"* ]]; then
    echo "BLOCKED: Access to sensitive file '$FILE_PATH' denied." >&2
    echo "Use environment variables instead of reading secret files directly." >&2
    exit 2
  fi
done

exit 0
