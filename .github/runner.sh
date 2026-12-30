#!/usr/bin/env bash
# 임시 서버를 한 번만 연결합니다. 배포 작업 하나를 마치면 등록이 자동으로 풀립니다.
set -euo pipefail
unset GITHUB_TOKEN GH_TOKEN || true
[ "$(uname -m)" = x86_64 ] || { echo "지원하지 않는 서버 종류입니다: $(uname -m)"; exit 1; }
echo "Runners 화면의 ./config.sh 줄을 통째로 붙여 넣고 Enter를 누르세요."
echo "(화면에는 보이지 않습니다)"
read -rs LINE; echo
TOKEN=$(printf '%s' "$LINE" | sed -E 's/.*--token[ =]+//' | tr -d '[:space:]')
[[ "$TOKEN" =~ ^[A-Z0-9]{20,}$ ]] || { echo "등록 토큰을 찾지 못했습니다. 다시 실행해 주세요."; exit 1; }
DIR=$(mktemp -d); cd "$DIR"
V=$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/actions/runner/releases/latest | sed 's|.*/v||')
echo "서버 프로그램 $V 을 받는 중입니다."
curl -fsSL "https://github.com/actions/runner/releases/download/v$V/actions-runner-linux-x64-$V.tar.gz" | tar xz
sudo ./bin/installdependencies.sh >/dev/null 2>&1 || true
./config.sh --unattended --ephemeral --url https://github.com/JBelief/verse2027 --token "$TOKEN" --name "temp-$RANDOM" --labels verse-temp
unset TOKEN LINE
echo "연결되었습니다. 이 창을 닫지 마세요."
./run.sh
echo "끝났습니다. 이제 Codespace를 삭제하셔도 됩니다."
