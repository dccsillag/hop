#!/usr/bin/env bash

# Hop v0.0.1-dev -- https://github.com/dccsillag/hop
# Copyright (c) 2026 Daniel Csillag (https://dccsillag.xyz/). All rights reserved.
# Licensed under the MIT license.
VERSION=0.0.2-dev
set -e

# Utils:
say() {
    echo "$(tput bold)$(tput setaf 2)hop:$(tput sgr0)" "$@"
}
complain() {
    echo "$(tput bold)$(tput setaf 9)hop:$(tput sgr0)" "$@" 1>&2
}
print_help() {
    echo "Hop version $VERSION"
    echo "Usage:"
    echo "  hop [remote_host] [command_to_run]  # sync files and run the command in the remote machine"
    echo "  hop [remote_host] --clean           # remove the directory in the remote machine"
    echo "  hop [remote_host] --ssh             # sync files and SSH into the remote machine, in the synced directory"
    echo "  hop [remote_host] --send [files]    # send the given files to the remote machine (even if they are gitignored)"
    echo "  hop [remote_host] --get [files]     # fetch the given files from the remote machine (even if they are gitignored)"
    echo "  hop [remote_host] --remove [files]  # remove the given files from the remote machine"
}

do_sync() {
    user_and_machine="$1"
    remote_dir="$2"

    say "syncing files to $user_and_machine:$remote_dir"
    rsync -azP --progress -h --delete --mkpath \
        --filter=':- .gitignore' \
        --delete-after \
        ./ "$user_and_machine:$remote_dir/"
        # --exclude='/.git' \
}

check_all_are_relative_paths() {
    for path in "$@"; do
        case "$path" in
            ''|/*|..|../*|*/..|*/../*)
                complain "expected a project-relative path without '..': $path"
                exit 1
                ;;
        esac
    done
}

# Check whether we have the required dependencies
command -v rsync >/dev/null || { complain "fatal: missing required dependency 'rsync'"; exit 1; }
command -v ssh >/dev/null || { complain "fatal: missing required dependency 'ssh'"; exit 1; }
command -v sha256sum >/dev/null || { complain "fatal: missing required dependency 'sha256sum'"; exit 1; }

# Gather info about the project/environment
hostname="$(hostname)"
hash="$(pwd | sha256sum | cut -d' ' -f1)"
remote_dir=".local/share/hop/${hostname}-${hash}"

# Parse command line arguments
if [ $# = 0 ]; then
    print_help
    exit 1
fi
user_and_machine="$1"
shift 1
if [ $# = 0 ]; then
    complain "not enough arguments were given"
    print_help
    exit 1
fi

# And now do the commmand:
case "$1" in
    --clean) # erase the directory on the remote machine
        # shellcheck disable=SC2029  # the $remote_dir is meant to be resolved in the client-side
        ssh -q -t "$user_and_machine" "rm -rf '$remote_dir'"
        ;;
    --send)
        shift
        if [ $# = 0 ]; then
            complain "--send requires at least one file or directory"
            exit 1
        fi
        check_all_are_relative_paths "$@"

        # Prefix paths so rsync doesn't treat leading '#' or ';' as comments.
        printf './%s\0' "$@" | rsync -arzPh --mkpath --no-implied-dirs \
            --from0 --files-from=- -- "./" "$user_and_machine:$remote_dir/"
        ;;
    --get)
        shift
        if [ $# = 0 ]; then
            complain "--get requires at least one file or directory"
            exit 1
        fi
        check_all_are_relative_paths "$@"

        # Prefix paths so rsync doesn't treat leading '#' or ';' as comments.
        printf './%s\0' "$@" | rsync -arzPh --mkpath --no-implied-dirs \
            --from0 --files-from=- -- "$user_and_machine:$remote_dir/" "./"
        ;;
    --remove) # remove files (potentially gitignored) from the machine
        # # XXX should probably be a single rm-within-ssh call instead of a loop
        # for path_to_remove in "$@"
        # do
        #     ssh "$user_and_machine" "set -x && rm '$remote_dir/$path_to_remove'"  # `set -x` to print the rm command to the user
        # done
        : # TODO
        ;;
    --ssh) # SSH into the remote machine, in the path
        do_sync "$user_and_machine" "$remote_dir"

        say "SSHing into the machine"
        ssh -q -t "$user_and_machine" "cd '$remote_dir' && exec \$SHELL -il"
        ;;
    --*) # fallback clase for a mismatched flag
        complain "unknown argument $1"
        print_help
        ;;
    *) # Sync & run a command
        do_sync "$user_and_machine" "$remote_dir"

        command_to_run="$(printf "%q " "$@")"  # to preserve quoting
        say "running $command_to_run"
        ssh -q -t "$user_and_machine" "
            set -e
            if [ -f .hoprc ]; then . ./.hoprc; fi
            cd '$remote_dir'
            if [ -f .hoprc ]; then . ./.hoprc; fi
            $command_to_run
        "
        ;;
esac
