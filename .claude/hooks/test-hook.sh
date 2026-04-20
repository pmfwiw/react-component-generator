#!/bin/bash
SH=".claude/hooks/deny-sensitive-files.sh"

pass=0
fail=0

check() {
  local label="$1"
  local expect="$2"
  local input="$3"

  local out
  out=$(echo "$input" | bash "$SH" 2>/dev/null)

  if [[ "$expect" == "block" && "$out" == *'"decision":"block"'* ]]; then
    echo "BLOCK $label"
    ((pass++))
  elif [[ "$expect" == "pass" && -z "$out" ]]; then
    echo "PASS  $label"
    ((pass++))
  else
    echo "FAIL  $label (expected=$expect, got='$out')"
    ((fail++))
  fi
}

de=".env"
del=".env.local"
dep=".env.production"

echo "=== 차단 케이스 ==="
check "Read .env"              block "{\"tool_name\":\"Read\",\"tool_input\":{\"file_path\":\"$de\"}}"
check "Read .env.local"        block "{\"tool_name\":\"Read\",\"tool_input\":{\"file_path\":\"/project/$del\"}}"
check "Bash: cat .env"         block "{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"cat $de\"}}"
check "Bash: type .env"        block "{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"type $de\"}}"
check "Bash: cat .env.prod"    block "{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"cat $dep\"}}"
check "Bash: source .env"      block "{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"source $de\"}}"
check "Bash: head -n5 .env"    block "{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"head -n5 $de\"}}"
check "Grep path .env"         block "{\"tool_name\":\"Grep\",\"tool_input\":{\"path\":\"$de\"}}"
check "Edit .env"              block "{\"tool_name\":\"Edit\",\"tool_input\":{\"file_path\":\"$de\"}}"

echo ""
echo "=== 허용 케이스 ==="
check "Read App.tsx"            pass '{"tool_name":"Read","tool_input":{"file_path":"src/App.tsx"}}'
check "Bash: ls -la"            pass '{"tool_name":"Bash","tool_input":{"command":"ls -la"}}'
check "Bash: grep API index.ts" pass '{"tool_name":"Bash","tool_input":{"command":"grep API src/index.ts"}}'

echo ""
echo "결과: $pass/$((pass + fail)) 통과"
