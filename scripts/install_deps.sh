#!/usr/bin/env bash
# ctrip-travel-query 前置依赖自检。
#
#   bash scripts/install_deps.sh --check   # 只报告，不安装
#   bash scripts/install_deps.sh           # 检查 + 打印需要人工完成的步骤
#
# 退出码：0 就绪，可以继续；1 该装的没装上；2 还差人工门禁（安装到技能目录 / 登录携程）。
set -u

CHECK_ONLY=0
[ "${1:-}" = "--check" ] && CHECK_ONLY=1

ok()   { printf '  [ok]   %s\n' "$1"; }
miss() { printf '  [miss] %s\n' "$1"; }
todo() { printf '  [todo] %s\n' "$1"; }

echo "== ctrip-travel-query 依赖自检 =="

need_human=0
failed=0

# 1) 运行时：本技能是纯 Agent 技能，没有本地代码；只需要 bash 与 python3（客户端自检脚本用）
if command -v python3 >/dev/null 2>&1; then
  ok "python3 $(python3 -c 'import sys;print("%d.%d"%sys.version_info[:2])' 2>/dev/null)"
else
  miss "python3 未安装（macOS 可执行 xcode-select --install 或 brew install python3）"
  failed=1
fi

# 2) 安装位置：技能目录必须落在客户端会扫描的 skills 根目录下
roots="$HOME/.agents/skills
$HOME/Library/Application Support/Doubao/Default/.doubao/agent_mode/workspace/.user_skills
$HOME/Library/Application Support/Doubao/Default/.doubao/agent_mode/workspace/.skills"

found=""
while IFS= read -r root; do
  [ -n "$root" ] || continue
  if [ -f "$root/ctrip-travel-query/SKILL.md" ]; then
    found="$root/ctrip-travel-query"
    break
  fi
done <<EOF
$roots
EOF

if [ -n "$found" ]; then
  ok "技能已安装: $found"
else
  todo "技能还没装进客户端技能目录。把本仓库放进任一 skills 根目录，例如：
       mkdir -p \"\$HOME/.agents/skills\"
       ln -s \"\$(pwd)\" \"\$HOME/.agents/skills/ctrip-travel-query\"
       然后在客户端重新加载技能。"
  need_human=1
fi

# 3) 浏览器能力：查询靠客户端的 browser-use（复用已开的浏览器窗口），无法从命令行验证
todo "确认客户端具备 browser-use 能力，且浏览器已打开（技能复用已开的窗口，不另起一个）。"
todo "酒店列表/详情需要携程账号登录；机票、火车票列表页免登录。登录由你自己在浏览器里完成，本脚本不代登录。"

echo
if [ "$failed" -ne 0 ]; then
  echo "结论：有依赖没装上（退出码 1）。"
  exit 1
fi
if [ "$need_human" -ne 0 ]; then
  echo "结论：还差人工步骤（退出码 2）。做完上面 [todo] 项后重跑本脚本。"
  exit 2
fi
if [ "$CHECK_ONLY" -eq 1 ]; then
  echo "结论：检查通过（--check 模式，未做任何安装）。"
else
  echo "结论：就绪（退出码 0）。"
fi
exit 0
