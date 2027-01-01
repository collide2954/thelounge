#!/bin/sh
# Write the patched source: the upstream release, then each patch of patches/series in order.
# Usage: ./source.sh [DIRECTORY]
set -eu

here=$(cd "$(dirname "$0")" && pwd)
. "$here/upstream"
out=${1:-$here/build/source}

if [ -e "$out" ]; then
	echo "source.sh: $out already exists. Remove it or name another directory." >&2
	exit 1
fi

git init -q "$out"
git -C "$out" fetch -q --depth 1 "$UPSTREAM_URL" "$UPSTREAM_COMMIT"
git -C "$out" checkout -q --detach FETCH_HEAD

while read -r patch; do
	case $patch in '' | '#'*) continue ;; esac
	# The committer is fixed, so that the same series always gives the same commits.
	GIT_COMMITTER_NAME=source.sh GIT_COMMITTER_EMAIL=source.sh@invalid \
		git -C "$out" am -q --committer-date-is-author-date "$here/patches/$patch" || {
		echo "source.sh: $patch does not fit." >&2
		exit 1
	}
done <"$here/patches/series"
