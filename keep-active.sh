#!/usr/bin/env bash
set -euo pipefail

days="${INPUT_DAYS:-58}"
branch="${INPUT_BRANCH:-${GITHUB_REF_NAME:-main}}"
commit_message="${INPUT_COMMIT_MESSAGE:-chore: keep repo active [skip ci]}"
git_user_name="${INPUT_GIT_USER_NAME:-github-actions[bot]}"
git_user_email="${INPUT_GIT_USER_EMAIL:-41898282+github-actions[bot]@users.noreply.github.com}"
dry_run="${INPUT_DRY_RUN:-false}"

set_output() {
	if [ -n "${GITHUB_OUTPUT:-}" ]; then
		echo "$1" >>"$GITHUB_OUTPUT"
	fi
}
set_output "pushed=false"

last_commit_ts="$(git log -1 --format=%ct 2>/dev/null || echo 0)"
now_ts="$(date +%s)"
diff_days=$(((now_ts - last_commit_ts) / 86400))

echo "Last commit: $(git log -1 --format='%h %cd' --date=iso 2>/dev/null || echo 'unknown')"
echo "Days since last commit: ${diff_days} (threshold: ${days})"

if [ "${diff_days}" -le "${days}" ]; then
	echo "Repository is active, nothing to do."
	exit 0
fi

echo "Repository inactive, preparing keep-alive commit..."

git config user.name "${git_user_name}"
git config user.email "${git_user_email}"

if [ "${dry_run}" = "true" ]; then
	echo "Dry run: would push empty commit '${commit_message}' to ${branch}."
	exit 0
fi

git commit --allow-empty -m "${commit_message}"
git push origin "HEAD:${branch}"
set_output "pushed=true"
echo "Pushed keep-alive commit to ${branch}."
