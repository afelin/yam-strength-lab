# Posts or updates lyam's one comment on the pull request, unless a newer commit was pushed meanwhile.
# Usage: bash post-comment.sh <comment file>. Needs GH_TOKEN, GITHUB_REPOSITORY, PR_NUMBER and PR_HEAD_SHA.
set -euo pipefail
now="$(gh api "repos/$GITHUB_REPOSITORY/pulls/$PR_NUMBER" --jq .head.sha)"
[ "$now" = "$PR_HEAD_SHA" ] || { echo "::notice::lyam: a newer commit was pushed, so this run posts nothing."; exit 0; }
id="$(gh api --paginate "repos/$GITHUB_REPOSITORY/issues/$PR_NUMBER/comments" --jq '.[] | select(.user.login == "github-actions[bot]" and (.body | startswith("<!-- CoreRig verdict -->"))) | .id')"
id="${id%%[!0-9]*}"
if [ -n "$id" ]; then gh api --method PATCH "repos/$GITHUB_REPOSITORY/issues/comments/$id" -F body=@"$1" > /dev/null
else gh api --method POST "repos/$GITHUB_REPOSITORY/issues/$PR_NUMBER/comments" -F body=@"$1" > /dev/null; fi
