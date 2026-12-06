# MachOS optional packages

Optional applications and software ports for MachOS, built and installed separately from the core system.

The main [MachOS](https://github.com/Wmakes/MachOS) contains the operating system and SDK. [machos-repository](https://github.com/Wmakes/machos-repository) handles the package catalogue, signatures, and published `.mpa` downloads.

Each program has its own source, helper modules, Mach manifest, package definition, and GPL-3.0-only license. Keep this checkout beside `MachOS`; builds use its SDK, standard library checkout, and package builder.

Run `./build.sh calc`, `./build.sh neofetch`, or `./build.sh all` (the default). Set `PROFILE=debug` for debug binaries. Unsigned packages are written to `out/packages/NAME-VERSION-x86_64.mpa`, ready to sign and publish separately. Generated dependency copies, binaries, and archives stay out of Git.
