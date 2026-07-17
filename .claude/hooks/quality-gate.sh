#!/usr/bin/env bash
# PostToolUse hook: auto-run linters and quality checks after file edits
# Triggered after Write/Edit tool calls

INPUT=$(cat)
TOOL_NAME=$(echo "$INPUT" | python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('tool',''))" 2>/dev/null)

# Only run for write/edit operations
if [ "$TOOL_NAME" != "Write" ] && [ "$TOOL_NAME" != "Edit" ]; then
  exit 0
fi

FILE_PATH=$(echo "$INPUT" | python3 -c "
import json,sys
d=json.load(sys.stdin)
tool_input = d.get('tool_input',{}) or {}
print(tool_input.get('file_path','') or tool_input.get('path',''))
" 2>/dev/null)

# Skip if no file path
if [ -z "$FILE_PATH" ]; then
  exit 0
fi

# If it's a Python file, run basic syntax check
if [[ "$FILE_PATH" == *.py ]]; then
  python3 -m py_compile "$FILE_PATH" 2>/dev/null
  if [ $? -ne 0 ]; then
    echo "[quality] Python syntax error detected in $FILE_PATH"
  fi
fi

# If it's a shell script, check syntax
if [[ "$FILE_PATH" == *.sh ]]; then
  bash -n "$FILE_PATH" 2>/dev/null
  if [ $? -ne 0 ]; then
    echo "[quality] Shell syntax error detected in $FILE_PATH"
  fi
fi

exit 0
