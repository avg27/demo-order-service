#!/usr/bin/env bash
# 버전 태그가 붙은 주문 API 이미지 세 개를 만들어요.
#   v1.8.1  정상. main 그대로
#   v1.8.2  쿠폰 버그. demo/v1.8.2 브랜치 (./scripts/inject-bug.sh로 만들어요)
#   v1.8.3  v1.8.2에서 버전 숫자만 올린 것
# 작업 폴더는 건드리지 않아요. 커밋된 내용만 꺼내서 빌드해요.
#
# 사용: ./scripts/build-version-images.sh [--push] [--dry-run]
#   --push     만든 이미지를 저장소에 올려요. 이미 있는 버전 태그는 덮어쓰지 않아요
#   --dry-run  docker 명령을 실행하지 않고 보여 주기만 해요
# 바꿀 수 있는 값: IMAGE, GOOD_REF(기본 main), BUG_REF(기본 demo/v1.8.2)
set -euo pipefail
cd "$(dirname "$0")/.."

IMAGE=${IMAGE:-ghcr.io/avg27/demo-order-service}
GOOD_REF=${GOOD_REF:-main}
BUG_REF=${BUG_REF:-demo/v1.8.2}
SERVICE_FILE=src/main/java/io/github/avg27/demo/order/OrderService.java
PUSH=0
DRY_RUN=0

die() { echo "$*" >&2; exit 1; }

for arg in "$@"; do
  case $arg in
    --push) PUSH=1 ;;
    --dry-run) DRY_RUN=1 ;;
    -h | --help) sed -n '2,11p' "$0"; exit 0 ;;
    *) die "모르는 옵션이에요: $arg" ;;
  esac
done

# docker 명령을 실행해요. --dry-run이면 보여 주기만 해요.
run() {
  if (( DRY_RUN )); then echo "+ $*"; else "$@"; fi
}

git rev-parse --verify -q "$GOOD_REF^{commit}" > /dev/null ||
  die "$GOOD_REF 를 찾지 못했어요."
git rev-parse --verify -q "$BUG_REF^{commit}" > /dev/null ||
  die "$BUG_REF 를 찾지 못했어요. ./scripts/inject-bug.sh로 만든 뒤 git switch main으로 돌아와 주세요."

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

# build <버전> <가져올 곳> <쿠폰 null 처리가 있어야 하면 yes>
build() {
  local version=$1 ref=$2 want_check=$3 dir="$WORK/$1" sha has_check=no
  sha=$(git rev-parse "$ref^{commit}")
  mkdir -p "$dir"
  git -c core.autocrlf=false archive "$ref" | tar -x -C "$dir"

  # 버전과 코드가 맞는지 확인해요. 정상 버전에 버그가 있거나 그 반대면 시연이 틀어져요.
  if grep -q 'coupon == null' "$dir/$SERVICE_FILE"; then has_check=yes; fi
  [[ $has_check == "$want_check" ]] ||
    die "v$version 을 만들 $ref 의 코드가 기대와 달라요. 쿠폰 null 처리: 기대 $want_check, 실제 $has_check"

  sed -i "s/^version = \".*\"/version = \"$version\"/" "$dir/build.gradle.kts"
  grep -q "^version = \"$version\"" "$dir/build.gradle.kts" ||
    die "build.gradle.kts에서 버전 줄을 찾지 못했어요."

  echo "v$version 을 만들어요 ($ref, ${sha:0:7})"
  run docker build -t "$IMAGE:v$version" \
    --label "org.opencontainers.image.version=$version" \
    --label "org.opencontainers.image.revision=$sha" \
    "$dir"
}

push() {
  local tag="$IMAGE:v$1"
  if (( ! DRY_RUN )) && docker manifest inspect "$tag" > /dev/null 2>&1; then
    echo "$tag 는 이미 저장소에 있어서 올리지 않았어요."
    return
  fi
  run docker push "$tag"
}

build 1.8.1 "$GOOD_REF" yes
build 1.8.2 "$BUG_REF" no
build 1.8.3 "$BUG_REF" no

if (( PUSH )); then
  for version in 1.8.1 1.8.2 1.8.3; do push "$version"; done
fi

echo "끝났어요."
run docker image ls "$IMAGE"
