#!/bin/sh
# A new volume belongs to root. Give it to the user node, then run The Lounge as that user.
set -eu
: "${THELOUNGE_HOME:=/var/opt/thelounge}"
export THELOUNGE_HOME
if [ "$(id -u)" = 0 ]; then
	mkdir -p "$THELOUNGE_HOME"
	chown -R node:node "$THELOUNGE_HOME"
	exec setpriv --reuid=node --regid=node --init-groups thelounge "$@"
fi
exec thelounge "$@"
