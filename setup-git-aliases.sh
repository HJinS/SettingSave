#!/usr/bin/env bash
# setup-git-aliases.sh
set -euo pipefail

# 삭제 대상 미리보기 (dry run)
LIST_GONE=$(cat <<'EOF'
!git fetch -p && git for-each-ref --format='%(refname:short) %(upstream:track)' refs/heads | awk '$2 == "[gone]" {print $1}'
EOF
)

# 실제 삭제
PRUNE_GONE=$(cat <<'EOF'
!git fetch -p && git for-each-ref --format='%(refname:short) %(upstream:track)' refs/heads | awk '$2 == "[gone]" {print $1}' | xargs -r git branch -D
EOF
)

git config --global alias.list-gone "$LIST_GONE"
git config --global alias.prune-gone "$PRUNE_GONE"

echo "✅ 등록 완료: git list-gone / git prune-gone"
