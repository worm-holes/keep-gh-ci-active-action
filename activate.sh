last_commit_ts=$(git log -1 --format=%ct 2>/dev/null)
now_ts=$(date +%s)
diff_days=$(((now_ts - last_commit_ts) / 86400))
if [ $diff_days -gt 58 ]; then
	git config --global user.name "${{ secrets.GIT_NAME }}"
	git config --global user.email "${{ secrets.GIT_EMAIL }}"
	git commit --allow-empty -m "chore: keep repo active [skip ci]"
	git push origin HEAD:main
else
	echo "Last activity at $(date -d "@$last_commit_ts" '+%Y-%m-%d %H:%M:%S')"
fi