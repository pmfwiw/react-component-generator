#!/bin/bash

export PATH="$PATH:/c/Users/masocampus/AppData/Local/Microsoft/WinGet/Links"

# jq 미설치 방어
command -v jq >/dev/null 2>&1 || exit 0

file=$(jq -r '.tool_input.file_path // empty' 2>/dev/null)

# 빈 입력 방어
[ -z "$file" ] && exit 0

# 경로 구분자 정규화 (백슬래시 → 슬래시)
file="${file//\\//}"

# 경로 필터링: /src/ 포함 여부
[[ "$file" == */src/* ]] || exit 0

# 확장자 필터링: .ts 또는 .tsx 만
[[ "$file" == *.ts || "$file" == *.tsx ]] || exit 0

# 테스트 파일 자체는 제외
[[ "$file" == *.test.ts || "$file" == *.test.tsx ]] && exit 0

# 테스트 파일 경로 계산
base="${file%.*}"         # 확장자 제거
base="${base%.test}"      # 혹시 남은 .test 제거 (이중 안전)

test_ts="${base}.test.ts"
test_tsx="${base}.test.tsx"

# 테스트 파일 존재 확인 — 하나라도 있으면 OK
[ -f "$test_ts" ] || [ -f "$test_tsx" ] && exit 0

# TDD 리마인더 출력 (stderr, 차단 없음)
{
  echo "⚠ TDD 리마인더: 테스트 파일이 없습니다 → $file"
  echo "  ~/.claude/rules/tdd.md 의 RED-GREEN-REFACTOR 사이클을 확인하세요."
  echo "  테스트 전에 프로덕션 코드를 먼저 작성했다면 '삭제 강제 규칙'을 기억하세요."
} >&2

exit 0
