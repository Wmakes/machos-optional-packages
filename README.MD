# MachOS optional packages

Optional applications and software ports for MachOS, built and installed separately from the core system.

The main [MachOS](https://github.com/Wmakes/MachOS) contains the operating system and SDK. [machos-repository](https://github.com/Wmakes/machos-repository) handles the package catalogue, signatures, and published `.mpa` downloads.

Each package carries its build inputs and package definition. `calc` and `neofetch` carry GPL-3.0-only source; `mach` fetches pinned upstream MIT-licensed source and applies the patch kept here. Keep this checkout beside `MachOS`; builds use its SDK, standard library checkout, and package builder.

Run `./build.sh calc`, `./build.sh neofetch`, `./build.sh mach`, or `./build.sh all` (the default). Set `PROFILE=debug` for debug binaries. Unsigned packages are written to `out/packages/NAME-VERSION-x86_64.mpa`, ready to sign and publish separately. Generated dependency copies, binaries, and archives stay out of Git.

The `mach` package builds upstream Mach 8.24.10 from its pinned source with the small MachOS target patch in `mach/patches/`. It uses the sibling MachOS checkout’s std fork and downloads Mach’s pinned build dependencies on the first build. MachOS cannot yet report the current executable path, so the compiler’s LSP command cannot relaunch itself there.

Each package owns its offline wiki topic. Edit `NAME/wiki/NAME.md`; `build.sh` renders it into the package’s `/usr/share/wiki/NAME.txt` and `NAME.links` and creates `/usr/share/wiki/index.d/NAME.tsv`. The topic appears in `wiki` when the package is installed and disappears when it is removed.
