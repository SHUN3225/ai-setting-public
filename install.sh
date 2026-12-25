#!/usr/bin/env bash
# Claude Code 와 이 저장소의 설정을 새 기계에 깐다.
#   ./install.sh          이미 있는 것은 넘어간다
#   ./install.sh --force  덮어쓴다 (날짜 붙여 백업)
set -uo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
dest="${CLAUDE_HOME:-$HOME/.claude}"
stamp="$(date +%Y%m%d-%H%M%S)"
force=0
[ "${1:-}" = "--force" ] && force=1

echo
echo "[1/4] Claude Code"
if command -v claude >/dev/null 2>&1; then
  echo "  이미 있음 ($(claude --version 2>&1 | head -1)) - 넘어감"
elif command -v npm >/dev/null 2>&1; then
  echo "  npm 으로 설치 중..."
  npm install -g @anthropic-ai/claude-code || { echo "  npm 설치 실패"; exit 1; }
else
  echo "  npm 이 없다. Node.js 를 먼저 깐다: https://nodejs.org"
  exit 1
fi

echo
echo "[2/4] 설정 파일"
# 저장소가 성한지 먼저 본다. 없는 것을 복사하고 "설치 완료"라고 찍으면 안 된다.
for f in CLAUDE.md settings.json; do
  [ -f "$here/claude/$f" ] || { echo "  저장소가 깨졌다: claude/$f 이 없다"; exit 1; }
done

mkdir -p "$dest" || { echo "  $dest 를 만들 수 없다"; exit 1; }
for f in CLAUDE.md settings.json; do
  target="$dest/$f"
  if [ -e "$target" ] && [ "$force" -eq 0 ]; then
    echo "  이미 있음: $f - 넘어감 (--force 로 덮어쓴다)"
    continue
  fi
  if [ -e "$target" ]; then
    cp "$target" "$target.bak-$stamp" || { echo "  백업 실패: $f"; exit 1; }
    echo "  백업: $f.bak-$stamp"
  fi
  cp "$here/claude/$f" "$target" || { echo "  복사 실패: $f"; exit 1; }
  echo "  설치: $f"
done

echo
echo "[3/4] 스킬"
if [ ! -d "$here/claude/skills" ]; then
  echo "  claude/skills 가 없다 - 저장소가 깨졌다"
  exit 1
fi
mkdir -p "$dest/skills" || { echo "  $dest/skills 를 만들 수 없다"; exit 1; }
n=0
for s in "$here"/claude/skills/*/; do
  [ -d "$s" ] || continue
  name="$(basename "$s")"
  target="$dest/skills/$name"
  if [ -e "$target" ] && [ "$force" -eq 0 ]; then
    echo "  이미 있음: $name - 넘어감"
    continue
  fi
  [ -e "$target" ] && mv "$target" "$target.bak-$stamp"
  cp -r "$s" "$dest/skills/" || { echo "  복사 실패: $name"; exit 1; }
  echo "  설치: $name"
  n=$((n + 1))
done
[ "$n" -eq 0 ] && echo "  새로 깐 스킬 없음"

echo
echo "[4/4] 플러그인"
# settings.json 의 extraKnownMarketplaces 만으로 설치까지 되는지 확실치 않아 CLI 로 부른다.
# 이미 깔려 있으면 claude 쪽에서 알아서 넘어간다.
for m in "JuliusBrussee/caveman" \
         "https://github.com/affaan-m/everything-claude-code.git" \
         "forrestchang/andrej-karpathy-skills"; do
  echo "  marketplace add $m"
  claude plugin marketplace add "$m" 2>&1 | sed 's/^/    /'
done
for p in "caveman@caveman" \
         "everything-claude-code@everything-claude-code" \
         "andrej-karpathy-skills@karpathy-skills"; do
  echo "  install $p"
  claude plugin install "$p" 2>&1 | sed 's/^/    /'
done

echo
echo "끝. 'claude' 를 실행해 로그인하면 된다."
echo "skipDangerousModePermissionPrompt 는 일부러 안 옮겼다 - 새 기계에서 한 번 직접 수락한다."
