<p align="center">
    <h1 align="center">Hop</h1>
</p>

Hop is a simple tool to synchronize files and run commands on remote machines.
For example, it allows the user to write code locally, and seamlessly transfer and execute it in a remote machine.

```
Usage:
  hop [remote_host] [command_to_run]  # sync files and run the command in the remote machine
  hop [remote_host] --clean           # remove the directory in the remote machine
  hop [remote_host] --ssh             # sync files and SSH into the remote machine, in the synced directory
  hop [remote_host] --send [files]    # send the given files to the remote machine (even if they are gitignored)
  hop [remote_host] --get [files]     # fetch the given files from the remote machine (even if they are gitignored)
```

Hop strives to be very minimal. It is a single, readable shell script (`hop.sh`), with under 100 lines of code (<120 including whitespace).

## Example usage

Suppose you are in a directory with the following files:

```console
$ ls -a
.gitignore  plot.py  simulation.py
```

Here the script `simulation.py` runs some heavy simulations (which we would like to run in a more powerful remote machine), and `plot.py` plots the results, saving an image `results.png`.
`.gitignore` simply specifies to ignore `/outputs` and `*.png`.

Let's start by running simulations on our powerful cluster, which we can reach via `ssh cluster`. Normally, to run the simulations locally, we would do `python simulation.py`; to run remotely with Hop, we can simply do:

```console
$ hop cluster python simulation.py
hop: syncing files to cluster:.local/share/hop/nikodym-%tmp%demo
building file list ... 
4 files to consider
simulation.py
            296B 100%       0B/s    0:00:00 (xfr#1, to-chk=0/4)
hop: running python simulation.py 
Running heavy computations... done!
```

This rsyncs the files in the current directory (respecting `.gitignore`) to the remote machine into an isolated directory, and then runs the given command (`python simulation.py`) in that directory.

We can now similarly plot the results:

```console
$ hop cluster python plot.py
hop: syncing files to cluster:.local/share/hop/nikodym-%tmp%demo
building file list ... 
4 files to consider
plot.py
             33B 100%       0B/s    0:00:00 (xfr#1, to-chk=1/4)
hop: running python plot.py 
Saved plot to results.png
```

We can now fetch the `results.png` file to view it locally:

```console
$ hop cluster --get results.png
receiving incremental file list
results.png
              0B 100%       0B/s    0:00:00 (xfr#1, to-chk=0/2)
$ ls -a
.gitignore  plot.py  results.png  simulation.py
```

## Installation

Run the `install.sh` script:

```console
$ curl https://raw.githubusercontent.com/dccsillag/hop/refs/heads/main/install.sh | bash
  % Total    % Received % Xferd  Average Speed  Time    Time    Time   Current
                                 Dload  Upload  Total   Spent   Left   Speed
100    672 100    672   0      0   6997      0                              0
Installing from GitHub repository 'dccsillag/hop'...
[...]
```

This will download `hop.sh` and install it to `~/.local/bin/hop` (if running as a normal user), or to `/usr/bin/hop` (if running as root).

Alternatively, you can also run `install.sh` from within a clone of this repository; in this case, the script will copy the cloned repository's `hop.sh` script rather than download it from GitHub, as well as adjust the version number to include the current commit hash.

```console
$ git clone https://github.com/dccsillag/hop.git
Cloning into 'hop'...
[...]
$ cd hop
$ ./install.sh
Installing from local clone in '.'...
[...]
```
