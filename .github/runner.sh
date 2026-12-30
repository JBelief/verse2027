#!/usr/bin/env bash
# 임시 서버를 한 번만 연결합니다. 배포 작업 하나를 마치면 등록이 풀리고, 받은 파일도 지웁니다.
set -euo pipefail
unset GITHUB_TOKEN GH_TOKEN || true
case "$(uname -s)-$(uname -m)" in
  Darwin-arm64) P=osx-arm64; KEEP="caffeinate -i" ;;
  Darwin-x86_64) P=osx-x64; KEEP="caffeinate -i" ;;
  Linux-x86_64) P=linux-x64; KEEP="" ;;
  *) echo "지원하지 않는 컴퓨터입니다: $(uname -sm)"; exit 1 ;;
esac
echo "Runners 화면의 ./config.sh 줄을 통째로 붙여 넣고 Enter를 누르세요."
echo "(화면에는 보이지 않습니다)"
read -rs LINE; echo
TOKEN=$(printf '%s' "$LINE" | sed -E 's/.*--token[ =]+//' | tr -d '[:space:]')
[[ "$TOKEN" =~ ^[A-Z0-9]{20,}$ ]] || { echo "등록 토큰을 찾지 못했습니다. 다시 실행해 주세요."; exit 1; }
DIR=$(mktemp -d); trap 'cd /; rm -rf "$DIR"' EXIT; cd "$DIR"
V=$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/actions/runner/releases/latest | sed 's|.*/v||')
echo "서버 프로그램 $V 을 받는 중입니다."
curl -fsSL "https://github.com/actions/runner/releases/download/v$V/actions-runner-$P-$V.tar.gz" | tar xz
./config.sh --unattended --ephemeral --url https://github.com/JBelief/verse2027 --token "$TOKEN" --name "temp-$RANDOM" --labels verse-temp
unset TOKEN LINE
echo "연결 중입니다. Listening for Jobs가 나오면 이 창을 닫지 말고 기다려 주세요."
$KEEP ./run.sh
echo "끝났습니다. 등록이 풀렸고 받은 파일도 지웁니다. 창을 닫으셔도 됩니다."
