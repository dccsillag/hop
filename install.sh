#!/bin/sh

set -ex

SCRIPT_DIR="$(dirname "$0")"

if [ "$(id -u)" = 0 ]
then  # running as root
    INSTALL_DIR="/usr/bin"
else  # running as a normal user
    INSTALL_DIR="$HOME/.local/bin"
fi

cp "$SCRIPT_DIR/hop.sh" "$INSTALL_DIR/hop"
