# Hop

TODO

```
Hop version 0.0.1
Usage:
  hop [remote_host] [command_to_run]  # sync files and run the command in the remote machine
  hop [remote_host] --clean           # remove the directory in the remote machine
  hop [remote_host] --ssh             # sync files and SSH into the remote machine, in the synced directory
  hop [remote_host] --send [files]    # send the given files to the remote machine (even if they are gitignored)
  hop [remote_host] --get [files]     # fetch the given files from the remote machine (even if they are gitignored)
  hop [remote_host] --remove [files]  # remove the given files from the remote machine
```

## Installation

Just run the `install.sh` script.
Will install to `~/.local/bin/hop` by default, or to `/usr/bin/hop` if running as root.

```sh
git clone https://github.com/dccsillag/hop.git
cd hop
./install.sh
```
