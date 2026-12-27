# Mach compiler

`mach` builds Mach language projects. This optional package supplies Mach 8.24.10 for building programs directly on MachOS.

## Build a project

```sh
mach --version
mach check . -t machos
mach build . -t machos -p release
mach run . -t machos
```

Run commands from the project directory, or replace `.` with its path. A MachOS project declares an x86_64 freestanding target named `machos` in `mach.toml`. Use `mach help` or `mach help build` for command options.

## Dependencies

`mach dep pull .` realizes dependencies declared by the project. Git dependencies need the `git` program available on the system; local path dependencies do not.

## Current limits

MachOS does not yet expose the loaded executable path, so Mach's LSP command cannot relaunch itself on this system. The compiler and its standard library are built as static executables.
