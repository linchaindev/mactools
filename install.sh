#!/bin/bash
# mactools installer — bin/* 을 ~/.local/bin 에 심볼릭 링크로 설치
# 사용법:  ./install.sh            설치
#          ./install.sh --uninstall  제거
#          MACTOOLS_PREFIX=/usr/local/bin ./install.sh   설치 위치 변경
set -e

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/bin"
DEST="${MACTOOLS_PREFIX:-$HOME/.local/bin}"

if [ "$1" = "--uninstall" ]; then
  for f in "$SRC"/*; do
    [ -f "$f" ] || continue
    n=$(basename "$f")
    # mactools 가 건 링크만 제거 (동명의 다른 파일은 건드리지 않음)
    if [ -L "$DEST/$n" ] && [ "$(readlink "$DEST/$n")" = "$f" ]; then
      rm "$DEST/$n" && echo "  제거됨: $n"
    fi
  done
  echo; echo "제거 완료."
  exit 0
fi

mkdir -p "$DEST"
n=0
for f in "$SRC"/*; do
  [ -f "$f" ] || continue
  chmod +x "$f"
  ln -sf "$f" "$DEST/$(basename "$f")"
  echo "  설치됨: $(basename "$f")  ->  $DEST/"
  n=$((n+1))
done
echo
echo "$n 개 도구를 $DEST 에 설치했습니다."

case ":$PATH:" in
  *":$DEST:"*)
    echo "PATH 설정 OK. 새 터미널 없이 바로 실행됩니다."
    echo
    echo "  ipkonfig"
    ;;
  *)
    rc=~/.zshrc; [ "$(basename "${SHELL:-/bin/zsh}")" = bash ] && rc=~/.bash_profile
    echo
    echo "!! $DEST 이(가) PATH에 없습니다. 아래를 그대로 복사해 실행하세요:"
    echo
    echo "  echo 'export PATH=\"$DEST:\$PATH\"' >> $rc && source $rc"
    echo
    echo "그 다음 'ipkonfig' 를 실행하면 됩니다."
    ;;
esac
