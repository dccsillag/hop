#!/bin/sh

set -e

if [ "$(id -u)" = 0 ]
then  # running as root
    INSTALL_DIR="/usr/bin"
else  # running as a normal user
    INSTALL_DIR="$HOME/.local/bin"
fi

case "$0" in
    *install.sh) # we are running locally
        SCRIPT_DIR="$(dirname "$0")"
        GIT_COMMIT="$(cd $SCRIPT_DIR && git rev-parse --short HEAD)"
        echo "Installing from local clone in '$SCRIPT_DIR'..."
        set -x
        cp "$SCRIPT_DIR/hop.sh" "$INSTALL_DIR/hop"
        sed -i 's/^VERSION=[^ ]\+$/\0-git_'"$GIT_COMMIT"'/' "$INSTALL_DIR/hop"
        chmod +x "$INSTALL_DIR/hop"
        ;;
    *) # looks like we are running from outside of a clone
        echo "Installing from GitHub repository 'dccsillag/hop'..."
        set -x
        curl -o "$INSTALL_DIR/hop" https://raw.githubusercontent.com/dccsillag/hop/refs/heads/main/hop.sh
        chmod +x "$INSTALL_DIR/hop"
        ;;
esac
