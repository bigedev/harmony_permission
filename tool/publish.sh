#!/usr/bin/env bash
# 本地发布 harmony_permission 到 pub.dev。
#
#   tool/publish.sh             先 dry-run，确认后发布
#   tool/publish.sh --dry-run   只跑检查
#
# 与 chinese_codec 的脚本相比，四处是 harmony_permission 自己的情况：
#   1. 这是 **Flutter 插件**（pubspec 声明 flutter sdk 与 plugin 段），分析、测试、
#      发布一律走 `flutter pub` —— `dart pub publish` 会以「依赖 flutter sdk」拒掉；
#   2. 两份 changelog（CHANGELOG.md / CHANGELOG.OpenHarmony.md）都要有本版小节，
#      标题严格写成 `## ${version} - ${YYYY-MM-DD}`；日期取 annotated tag 的 taggerdate，
#      本仓 tag 用纯包版本（0.1.1），没有 `-ohos-` 双轨后缀；
#   3. `.pubignore` 把 CHANGELOG.OpenHarmony.md 挡在包外：pub 只认根目录 CHANGELOG.md，
#      多一份会被要求改名，而那条 warning 算失败；
#   4. 不跑 `dart format`：这个仓库是旧式排版，实测 16 个文件里 13 个「会变」，
#      `--set-exit-if-changed` 会直接把发布挡死，真让它改写则是整仓重排。
#
# 环境上的坑，脚本自己处理：
#   1. 本机 ~/.zshrc 里设了 PUB_HOSTED_URL=https://pub.flutter-io.cn（国内镜像）。
#      镜像只读、不代理发布，直接照着发会以「requested authentication」失败。
#      publish 这几步单独把 PUB_HOSTED_URL 覆盖成 pub.dev；依赖解析不受影响。
#   2. 默认走本地 7897（Clash Verge 的 mixed 端口，http 与 socks5 同一个口）。
#      连不上就自动直连，不会因为代理没开而把发布卡死。换端口 PUB_PROXY=... 与
#      PUB_SOCKS_PROXY=...；强制直连用 PUB_PROXY=。
set -euo pipefail

cd "$(dirname "$0")/.."

FLUTTER_BIN="${FLUTTER_BIN:-flutter}"
PUB_PROXY="${PUB_PROXY-http://127.0.0.1:7897}"
PUB_SOCKS_PROXY="${PUB_SOCKS_PROXY-socks5://127.0.0.1:7897}"
PUB_PUBLISH_URL="${PUB_PUBLISH_URL:-https://pub.dev}"

# pub 的凭据位置随平台/版本不同：macOS 上是 ~/Library/Application Support/dart，
# Linux 与老版本在 $XDG_CONFIG_HOME/dart 或 ~/.config/dart。写死任何一个都会误判成
# 「没登录」，所以按候选顺序探测，也可以用 PUB_CREDENTIALS 直接指定。
CREDENTIALS="${PUB_CREDENTIALS:-}"
if [ -z "${CREDENTIALS}" ]; then
  for candidate in \
    "${XDG_CONFIG_HOME:-$HOME/.config}/dart/pub-credentials.json" \
    "$HOME/Library/Application Support/dart/pub-credentials.json"; do
    if [ -f "${candidate}" ]; then
      CREDENTIALS="${candidate}"
      break
    fi
  done
fi

# ---------- 版本与元数据一致性 ----------
VERSION="$(sed -n 's/^version:[[:space:]]*//p' pubspec.yaml | head -1)"
if [ -z "${VERSION}" ]; then
  echo 'pubspec.yaml 里没有 version'
  exit 1
fi
if grep -q '^publish_to:[[:space:]]*none' pubspec.yaml; then
  echo 'pubspec.yaml 还有 publish_to: none，pub 会拒绝发布'
  exit 1
fi
if ! grep -Eq '^repository:[[:space:]]*https://github\.com/' pubspec.yaml; then
  echo 'pubspec.yaml 的 repository 必须是 GitHub 地址（pana 不认 atomgit）'
  exit 1
fi

# 两份 changelog 的标题都要是 `## 版本 - 日期`，且日期一致。
VERSION_RE="${VERSION//./\\.}"
DATES=()
for changelog in CHANGELOG.md CHANGELOG.OpenHarmony.md; do
  if [ ! -f "${changelog}" ]; then
    echo "缺少 ${changelog}"
    exit 1
  fi
  line="$(grep -Em1 "^## ${VERSION_RE} - [0-9]{4}-[0-9]{2}-[0-9]{2}$" "${changelog}" || true)"
  if [ -z "${line}" ]; then
    echo "${changelog} 里没有 '## ${VERSION} - YYYY-MM-DD' 的小节，先补上再发"
    exit 1
  fi
  DATES+=("${line##* - }")
done
if [ "${DATES[0]}" != "${DATES[1]}" ]; then
  echo "两份 changelog 的 ${VERSION} 日期不一致：${DATES[0]} / ${DATES[1]}"
  exit 1
fi
CHANGELOG_DATE="${DATES[0]}"

# tag 已打时，日期必须对上 annotated tag 的 taggerdate；没打则留到发布后打纯版本 tag。
if git rev-parse -q --verify "refs/tags/${VERSION}" >/dev/null; then
  TAG_DATE="$(git for-each-ref --format='%(taggerdate:short)' "refs/tags/${VERSION}")"
  if [ -n "${TAG_DATE}" ] && [ "${TAG_DATE}" != "${CHANGELOG_DATE}" ]; then
    echo "changelog 日期 ${CHANGELOG_DATE} 与 tag ${VERSION} 的日期 ${TAG_DATE} 不一致"
    exit 1
  fi
else
  echo "== 提醒：tag ${VERSION} 还没打，发布后按 changelog 日期 ${CHANGELOG_DATE} 打 annotated tag =="
fi

if ! git remote get-url github >/dev/null 2>&1; then
  echo '没有 github remote，pub 的 repository 指向源码仓，先加：'
  echo '  git remote add github git@github.com:bigedev/harmony_permission.git'
  exit 1
fi

echo "== 版本 ${VERSION}（changelog 日期 ${CHANGELOG_DATE}），发布目标 ${PUB_PUBLISH_URL} =="
if [ -n "${PUB_HOSTED_URL:-}" ] && [ "${PUB_HOSTED_URL}" != "${PUB_PUBLISH_URL}" ]; then
  echo "   环境里 PUB_HOSTED_URL=${PUB_HOSTED_URL}（镜像，只读），publish 这几步会临时覆盖"
fi

# pub 会对「已签入但工作区被修改」的文件告警。这里只提示不硬挡：
# 发布前应先提交，但 --dry-run 要能在开发过程中随时跑。
if [ -n "$(git status --porcelain)" ]; then
  echo '注意：工作区不干净，pub 可能给出 modified in git 的 warning（pana 会算失败）：'
  git status --short
fi

# ---------- 代理（默认 7897，连不上就直连） ----------
if [ -n "${PUB_PROXY}" ]; then
  if curl -s -m 2 -o /dev/null "${PUB_PROXY}" 2>/dev/null; then
    export HTTP_PROXY="${PUB_PROXY}"
    export HTTPS_PROXY="${PUB_PROXY}"
    export ALL_PROXY="${PUB_SOCKS_PROXY}"
    export NO_PROXY="${NO_PROXY:-localhost,127.0.0.1}"
    echo "== 走代理 ${PUB_PROXY}（socks ${PUB_SOCKS_PROXY}）=="
  else
    echo "== ${PUB_PROXY} 连不上，直接直连 =="
  fi
fi

# ---------- 检查 ----------
# 没有 format 那一步，原因见文件头第 4 条。
echo '== analyze =='
"${FLUTTER_BIN}" analyze

echo '== test =='
"${FLUTTER_BIN}" test

echo '== dry run =='
# dry-run 把 warning 也算失败（退出码 1），工作区有未提交改动就会中招。
# 直接让 set -e 掐掉的话，看起来像「发布完了」却什么都没发生，所以这里自己接住。
if ! PUB_HOSTED_URL="${PUB_PUBLISH_URL}" "${FLUTTER_BIN}" pub publish --dry-run; then
  echo
  echo 'dry-run 没通过：上面的问题先处理掉再发（工作区有未提交改动也会被算成 warning）。'
  exit 1
fi

if [ "${1:-}" = '--dry-run' ]; then
  echo '只做了检查，没有发布'
  exit 0
fi

# ---------- 发布 ----------
if [ -z "${CREDENTIALS}" ]; then
  echo '还没登录 pub.dev（没找到 pub-credentials.json）。先执行：'
  echo "  PUB_HOSTED_URL=${PUB_PUBLISH_URL} ${FLUTTER_BIN} pub login"
  exit 1
fi
echo "== 凭据 ${CREDENTIALS} =="

echo
echo "即将发布 ${VERSION} 到 ${PUB_PUBLISH_URL}（Ctrl-C 取消）"
sleep 3
PUB_HOSTED_URL="${PUB_PUBLISH_URL}" "${FLUTTER_BIN}" pub publish --force

echo
echo "发布完成。别忘了打纯版本 tag（不加 -ohos- 后缀），并推到源码仓："
echo "  git tag -a ${VERSION} -m 'harmony_permission ${VERSION}'"
echo "  git push origin ${VERSION} && git push github ${VERSION}"
