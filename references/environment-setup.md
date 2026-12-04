# Build Environment — Detect, Install, Verify

Read this file before the first build on a user's machine, when the user asks to set up or check a Switch build environment, or when a build fails because devkitA64, libnx, `switch_rules`, or a portlib cannot be found.

This file tells you what to do; it is not a script. Run the steps yourself, adapt them to what you find, and stop to ask when a rule below says so.

## Ground Rules

- **Know where you are running.** The environment to set up is the user's own computer. If your commands run somewhere else, such as a chat app's cloud sandbox or a remote container the user will not build in, do not install or verify anything there and do not report the user's environment as ready. Instead, walk the user through the steps below so they can run them on their machine, and ask them for the output of the detection commands.
- **Detect before installing.** Most failures come from a half-configured existing install, not from a missing one. Never install a second toolchain next to a working one.
- **Ask before installing large components** (MSYS2, devkitPro packages, the full portlib set, the Atmosphère source tree). Ask where to install them; do not assume a drive or a directory. Respect the user's own conventions if they have stated any.
- **Use stock devkitPro libnx.** Do not `make install` a libnx fork or branch into `$DEVKITPRO/libnx`: it overwrites the pacman package, and the next `pacman -Syu` silently overwrites it back. If a project truly needs another libnx, install it into a separate staging copy and point that one build at it with `LIBNX` (see **4c**), after telling the user.
- **Never ask for, read, copy, or upload console keys** (`prod.keys`, `title.keys`) or any other material dumped from a console. If a tool needs them, tell the user where that tool expects them (`~/.switch/`) and let the user place them. Nothing in this file needs keys.
- **Report, do not hide.** If a step fails, stop at that step and report the exact command and error.

## 1. Detect

Check, in this order, and record the results:

1. `DEVKITPRO` environment variable, and whether the directory it points to exists.
2. A `pacman` that knows the `dkp-libs` repository: `pacman -Sl dkp-libs` (MSYS2) or `dkp-pacman -Sl dkp-libs` (Linux/macOS) lists packages.
3. The compiler runs: `$DEVKITPRO/devkitA64/bin/aarch64-none-elf-gcc --version`. The stock `devkit-env` profile only puts `$DEVKITPRO/tools/bin` on `PATH`; devkitPro's Makefile rules add the compiler directory themselves. A bare `aarch64-none-elf-gcc` that is "not found" is therefore normal — do not edit `PATH` or profile files to "fix" it.
4. Installed core packages: `pacman -Q libnx switch-tools devkitA64 devkit-env`.
5. Installed libnx version from step 4, compared with the bundled version in `THIRD_PARTY_NOTICES.md`.

If all of 1–4 succeed, skip to **4. Verify**. If only some succeed, repair the missing piece rather than reinstalling everything.

### libnx version mismatch

The installed libnx is what the compiler actually uses; the bundled headers under `references/libnx/` are the API reference. If the versions differ, tell the user. If the installed version is older, an API you found in the bundled headers may not exist yet on their machine — offer `pacman -Syu` to update. If it is newer, the bundled headers may lack a new API; check the installed header under `$DEVKITPRO/libnx/include/switch/` when in doubt.

## 2. Install the Base

### Windows — MSYS2 with devkitPro repositories

Two supported starting points:

- **devkitPro's graphical installer** (`devkitProUpdater`), which installs its own MSYS2. Tick the Switch component. Afterwards continue with **3. Install Packages**.
- **An existing or fresh plain MSYS2**, with devkitPro's repositories added. This works headlessly and is what the steps below describe.

For a fresh MSYS2, the self-extracting base archive installs without a wizard:

1. Download `msys2-x86_64-latest.sfx.exe` (and its `.sig`) from `https://repo.msys2.org/distrib/`. If the name has changed, list that directory rather than guessing. The signature is made with the MSYS2 installer key, which is not in pacman's keyring; verify it when a `gpg` is available, otherwise tell the user it was not verified.
2. Extract it to the directory the user chose: `<archive> -y -o<parent dir>` creates `<parent dir>\msys64`.
3. Start a login shell once so it creates the home directory and keyring: `<msys64>\usr\bin\bash.exe -lc true`.
4. Update the system with `pacman -Syuu --noconfirm`, each run in a **new** shell, until a run reports "there is nothing to do" for both the core and the full upgrade. The first run usually updates the MSYS2 core and then the shell exits with no output and a non-zero code — that is expected, not a failure; just run it again.

When running MSYS2 commands from PowerShell or another program:

- Prefer feeding the script to `bash.exe -l -s` on standard input over `bash -lc '…'`; PowerShell strips nested quotes.
- If another MSYS2 or devkitPro is already installed, clear inherited `DEVKITPRO`, `DEVKITARM`, `DEVKITPPC` and `DEVKITA64` before starting the new shell. A login shell's `devkit-env` profile resets `DEVKITPRO`, `DEVKITARM` and `DEVKITPPC` for its own root, but not `DEVKITA64`, and non-login shells skip it entirely, so a leftover value can point the build at the other install.

Adding devkitPro's repositories to plain MSYS2 (run inside the MSYS2 shell):

1. Import and locally sign the devkitPro packager key:
   - `pacman-key --recv BC26F752D25B92CE272E0F44F7FD5492264BB9D0 --keyserver keyserver.ubuntu.com`
   - `pacman-key --lsign BC26F752D25B92CE272E0F44F7FD5492264BB9D0`
2. Install the keyring package, which adds the remaining devkitPro keys, by giving the URL straight to pacman: `pacman -U --noconfirm https://pkg.devkitpro.org/devkitpro-keyring.pkg.tar.zst`. Do not download it with `curl` or `wget` first: devkitpro.org sits behind Cloudflare, which answers generic clients with an HTML block page (saved under the package's file name), while pacman's own requests get through.
3. Append to `/etc/pacman.conf`:
   ```
   [dkp-libs]
   Server = https://pkg.devkitpro.org/packages

   [dkp-windows]
   Server = https://pkg.devkitpro.org/packages/windows/$arch
   ```
4. `pacman -Sy`, then continue with **3. Install Packages**.

### Linux

Install devkitPro pacman with devkitPro's installer for the distribution (Debian/Ubuntu: `install-devkitpro-pacman` from `apt.devkitpro.org`; Arch-based: add the repositories and keyring to the system pacman). On Debian-based systems the command is `dkp-pacman` and needs `sudo`. Log out and back in (or source `/etc/profile.d/devkit-env.sh`) so `DEVKITPRO` is set.

### macOS

Install devkitPro pacman from its `.pkg` release, then use `sudo dkp-pacman`. Open a new terminal so `DEVKITPRO` is set.

These Linux/macOS steps were not re-verified when this guide was written. Check them against devkitPro's "Getting Started" and "devkitPro pacman" wiki pages. Web-fetch tools and plain `curl` are often blocked there by Cloudflare; if you cannot read the pages, say so and ask the user to open them rather than guessing URLs.

## 3. Install Packages

Use `--needed --noconfirm` so the step can be re-run safely. Replace `pacman` with `dkp-pacman` (with `sudo` where required) outside MSYS2.

**Minimum for NRO homebrew:** the `switch-dev` group (libnx, devkitA64, switch-tools, devkit-env, cmake helpers, deko3d, …) plus `make` and `git` where the system lacks them.

**Common portlibs**, only when the project needs them: `switch-sdl2`, `switch-mesa`, `switch-glad`, `switch-glm`, `switch-curl`, `switch-libjpeg-turbo`, `switch-libpng`, `switch-freetype`, `switch-opusfile`. Install what the project's Makefile links against.

**All Switch portlibs** (only when the user asks, e.g. to build many third-party projects): select every `dkp-libs` package whose name starts with `switch-`. `pacman -Sl` takes repository names only — `pacman -Sl dkp-libs switch-` fails because it treats `switch-` as a second repository — so filter its output instead: keep lines whose first field is `dkp-libs` and whose second field starts with `switch-`, and pass the second field to `pacman -S --needed --noconfirm`. At the time of writing this was about 80 packages and they installed together without conflicts. If a future conflict appears, pacman stops under `--noconfirm`; report the pair and exclude one.

**Atmosphère extras** (only for **4c**): `devkitARM`, `devkitarm-rules`, `hactool`, `switch-glm`, `switch-libjpeg-turbo`, `zip`, plus a Python 3 with the `lz4` module (and optionally `pycryptodome`).

Package names in old tutorials are often wrong. In particular, the `mingw-w64-x86_64-` (MINGW64) Python module packages have been dropped from MSYS2; use another environment's packages as described in **4c**. Confirm a name with `pacman -Si <name>` before installing it.

## 4. Verify

Run the levels in order and report each result. Use a fresh login shell so the environment comes from the installed profile, not from your current process.

### 4a. Toolchain

- `echo $DEVKITPRO` prints the devkitPro root (`/opt/devkitpro` inside MSYS2).
- `$DEVKITPRO/devkitA64/bin/aarch64-none-elf-gcc --version` prints a version (not on `PATH` by design; see **1**).
- `$DEVKITPRO/libnx/switch_rules` exists.
- `elf2nro` and `nacptool` run (from `switch-tools`).

### 4b. Bundled example — required

Copy only `Makefile` and `source/` from `references/switch-examples/graphics/printing/hello-world/` into a new empty directory outside this skill (never build inside `references/`), then run `make` there. Do not copy the whole directory: a stale `build/` or `.nro` left by an earlier build makes `make` report "nothing to do" and the test passes falsely. Success means a fresh `hello-world.nro` was produced. This takes seconds and needs no network.

If it fails, the environment is not ready; fix it before writing project code.

### 4c. Atmosphère — recommended stress test, ask first

Building Atmosphère exercises devkitA64, devkitARM, portlibs, Python tooling and large C++ code at once. If it builds, other homebrew will almost certainly build too. It downloads several hundred MB and takes a while, so ask before starting, and use a directory the user chooses.

1. Install the Atmosphère extras from **3**.
2. Python on Windows: the build calls `python`, which needs the `lz4` module. MSYS2's own `python` has no `lz4` package, so install `mingw-w64-ucrt-x86_64-python`, `mingw-w64-ucrt-x86_64-python-lz4` and `mingw-w64-ucrt-x86_64-python-pycryptodome`, and run the build from a UCRT64 login shell (`MSYSTEM=UCRT64`), where that Python comes first on `PATH`. Check with `python -c "import lz4"` before building. On Linux/macOS use the system Python with `pip install lz4` (in a virtual environment if the system Python refuses).
3. `git clone --recursive https://github.com/Atmosphere-NX/Atmosphere`, then check out the **latest release tag** (`git tag --sort=-v:refname`). Master is a moving target and can be broken on its own; build master only if the user asks. Record the tag and commit.
4. Run `make -j<cores>` in its root (about 10 minutes on a 16-thread machine). Success means `make` exits 0 and `out/nintendo_nx_arm64_armv8a/release/` contains `atmosphere-<version>-…zip` and `fusee.bin`.

**Atmosphère usually needs a newer libnx than devkitPro has released.** Its release tags are built against switchbrew/libnx master, so with the stock pacman libnx the build typically stops in `libstratosphere` with errors such as an `Fs…` type "does not name a type" or an `fs…` function "was not declared". That is a version mismatch, not a broken environment: 4a and 4b already prove the toolchain works. Downloading "the latest libnx" from switchbrew's GitHub releases does not help: those releases are source-only tags, and devkitPro's pacman `libnx` package is built from the newest one, so it is already the latest release. The APIs Atmosphère needs exist only on switchbrew/libnx master, after that release. Report the mismatch, then offer the user this optional path, which leaves the system libnx untouched:

1. Clone `https://github.com/switchbrew/libnx` into a work directory and run `make` there. If master's newest commit does not build either, step back one commit at a time until one does; record the commit used.
2. Create a staging copy: copy the **whole** `$DEVKITPRO/libnx` directory to `<staging>$DEVKITPRO/libnx` (other packages such as `deko3d` install headers there, and Atmosphère needs them), then run `make install DESTDIR=<staging>` in the libnx clone so it overwrites only the copy.
3. Rebuild Atmosphère from clean (`git clean -fdx`) with `LIBNX=<staging>$DEVKITPRO/libnx` exported. Atmosphère's makefiles honour `LIBNX`; nothing else needs to change.
4. Afterwards confirm the system copy is unchanged: `pacman -Qkk libnx deko3d` reports 0 altered files.

Interpreting failures:

- **Missing tool or package** (command not found, `No module named lz4`, missing header from a portlib) — an environment problem; fix it and rebuild.
- **libnx API missing or changed** — the version mismatch above. Never `make install` a newer libnx over `$DEVKITPRO/libnx` to make it pass (see Ground Rules).
- **An error inside Atmosphère's own code that no libnx explains** — that Atmosphère commit is broken; use the latest release tag instead.
- **Compiler internal error or out of memory** — retry with fewer parallel jobs.

Between attempts, start from `git clean -fdx`. On Windows, stopping the program that launched a build does not always stop MSYS2's `make` and compiler children; before rebuilding, check that no `make`/`cc1plus` processes from that MSYS2 root are still running, or two builds will write into the same tree.

## 5. Report

Summarize for the user: install location, how you started (existing / devkitPro installer / plain MSYS2), installed libnx version versus the bundled version, and the result of 4a, 4b, and (if run) 4c with the Atmosphère commit.
