#!/bin/sh
# Write the patched source: each upstream release, then the patches of its series in order.
# The patched irc-framework also goes into vendor/irc-framework of The Lounge.
# Usage: ./source.sh [DIRECTORY]
set -eu

here=$(cd "$(dirname "$0")" && pwd)
. "$here/upstream"
out=${1:-$here/build/source}
library=$(dirname "$out")/irc-framework

for dir in "$out" "$library"; do
	if [ -e "$dir" ]; then
		echo "source.sh: $dir already exists. Remove it or name another directory." >&2
		exit 1
	fi
done

# apply URL COMMIT DIRECTORY SERIES_DIRECTORY
apply() {
	git init -q "$3"
	git -C "$3" fetch -q --depth 1 "$1" "$2"
	git -C "$3" checkout -q --detach FETCH_HEAD

	while read -r patch; do
		case $patch in '' | '#'*) continue ;; esac
		# The committer is fixed, so that the same series always gives the same commits.
		GIT_COMMITTER_NAME=source.sh GIT_COMMITTER_EMAIL=source.sh@invalid \
			git -C "$3" am -q --committer-date-is-author-date "$4/$patch" || {
			echo "source.sh: $patch does not fit." >&2
			exit 1
		}
	done <"$4/series"
}

apply "$IRC_FRAMEWORK_URL" "$IRC_FRAMEWORK_COMMIT" "$library" "$here/patches/irc-framework"
apply "$UPSTREAM_URL" "$UPSTREAM_COMMIT" "$out" "$here/patches"

mkdir -p "$out/vendor/irc-framework"
git -C "$library" archive HEAD | tar x -C "$out/vendor/irc-framework"
