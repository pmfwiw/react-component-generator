#!/bin/bash
set -euo pipefail

export PATH="$PATH:/c/Users/masocampus/AppData/Local/Microsoft/WinGet/Links"

INPUT=$(cat)
TOOL_NAME=$(echo "$INPUT" | jq -r '.tool_name // ""')
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // ""')
CMD_PATH=$(echo "$INPUT" | jq -r '.tool_input.path // ""')
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // ""')

is_sensitive_file() {
  local f
  f=$(basename "$1")
  [[ "$f" =~ ^\.env$ ]] || [[ "$f" =~ ^\.env\. ]]
}

block() {
  echo "{\"decision\":\"block\",\"reason\":\"보안 정책: '$1'에 대한 접근이 차단되었습니다. .env 파일은 어떠한 방법으로도 읽을 수 없습니다.\"}"
  exit 0
}

# Read / Write / Edit / Glob / Grep: file_path 검사
if [[ -n "$FILE_PATH" ]] && is_sensitive_file "$FILE_PATH"; then
  block "$FILE_PATH"
fi

# Grep: path 검사
if [[ -n "$CMD_PATH" ]] && is_sensitive_file "$CMD_PATH"; then
  block "$CMD_PATH"
fi

# Bash: command에서 .env 파일 참조 검사
# (^|공백/슬래시) 뒤에 .env가 오고, 이후 점/공백/끝이 오는 패턴
if [[ "$TOOL_NAME" == "Bash" && -n "$COMMAND" ]]; then
  if echo "$COMMAND" | grep -qE '(^|[[:space:]/])\.env(\.[^[:space:]]*|[[:space:]]|$)'; then
    block ".env (Bash 명령어)"
  fi
fi
