# Projects Map — Real-World Homebrew for Architecture Reference

The bundled switch-examples cover single features. This index points to well-known open-source Switch projects for the things those examples do not show: system modules (sysmodules), `mitm` services, overlays, and full multi-screen applications.

These projects are **not bundled**. Each entry below gives the upstream URL, the release or commit that was checked, the license, and the files worth reading.

Last verified: 2026-12-04.

## Rules for Using These Projects

1. **The bundled libnx headers stay the API source of truth.** External projects may target a different libnx version, use deprecated calls (for example `hidScanInput` instead of `padUpdate`), or carry private helpers. Check every libnx call you take from them against `references/libnx/nx/include/switch/` before using it.
2. **Learn the structure, do not copy the code.** Almost all of these projects are GPL. Copying their code into a project under another license is a license violation. Use them to understand the architecture: process layout, `npdm` JSON, initialization order, IPC shape, and UI flow. Then write original code. Copying is fine only if the user's project uses a compatible license and keeps the notices. If so, tell the user which license applies.
3. **Fetch on demand, never vendor.** If you need to read one, make a shallow clone of the listed tag or commit into a temporary directory outside the user's project. For example:
   ```
   git clone --depth 1 --branch <tag> <url> <tmp>
   ```
   Or make a blobless clone and use `git show`. Do not add these projects to `references/` or to the user's repository.
4. **Prefer the listed ref.** It is the one that was checked. If the user needs newer behavior, check upstream for a later release and say which one you read.
5. **Out of scope.** This skill does not point to game installers, signature patches, piracy tools, or anything that extracts console keys. Do not search for such projects as references.

## Overlays (Ultrahand / libultrahand)

Ultrahand Overlay has replaced the older Tesla Menu as the overlay menu most people use. Its framework, libultrahand, is an extended fork of WerWolv's libtesla that works as a drop-in replacement: overlays written for libtesla build and run under it unchanged. Start new overlays with libultrahand. Mention libtesla only as the origin of the `tsl::` API.

An overlay is an `.ovl` file: an NRO that the `nx-ovlloader` sysmodule loads and the Ultrahand menu launches. A sysmodule usually does the real work, and the overlay is the user interface that talks to it over IPC.

| Project | Ref checked | License | What to read |
|---|---|---|---|
| [libultrahand](https://github.com/ppkantorski/libultrahand) | `v2.6.4` (`f407bac3da20bf670f204ef6d74fc971fa5f5518`) | GPL-2.0 | `README.md` (how to add it as a submodule, and the `SOURCES`/`INCLUDES` lines and "Makefile Directives" section); `libtesla/include/tesla.hpp` (the `tsl::Overlay`, `tsl::Gui`, and `tsl::elm::*` API); `libtesla/example/source/main.cpp` (a minimal overlay) |
| [Ultrahand-Overlay](https://github.com/ppkantorski/Ultrahand-Overlay) | `v2.6.4` (`06b2ca3eb9245ae2e82000d1d6d392a30e667bee`) | GPL-2.0 | `source/main.cpp` (a large real overlay built on libultrahand); `examples/*/package.ini` (the package format, for when the user wants an Ultrahand package instead of compiled code) |
| [nx-ovlloader (Ultrahand fork)](https://github.com/ppkantorski/nx-ovlloader) | `v2.0.4` (`ab272df516b098def492ad732801c61a51e7aceb`) | ISC | `source/main.c` (how the host process loads and switches overlay NROs, and how it sizes the heap) |
| [Status-Monitor-Overlay (libultrahand build)](https://github.com/ppkantorski/Status-Monitor-Overlay) | `v1.4.1+r5` (`e515ee1a6b27fe96ab0d8e7c3ed28aa1f962b7b9`) | GPL-2.0 | `source/main.cpp` and `source/modes/*.hpp` (several overlay display modes, reading hardware and system services); `include/sysclk/ipc.h` (an overlay acting as an IPC client of another sysmodule). The original `masagrator/Status-Monitor-Overlay` is archived. |

## Sysmodules and mitm Services

There are two ways to write a sysmodule:

- **Plain libnx:** override `__libnx_initheap` / `__appInit` and serve IPC with your own small server. The plain-libnx entries are sys-clk and sys-con.
- **Atmosphère's libstratosphere:** a C++ framework with server managers, mitm support, and `R_TRY`-style results. Most mitm services use this. The libstratosphere entries are ldn_mitm, MissionControl, and Atmosphère.

Pick the approach before you write code, because the two don't mix well.

| Project | Ref checked | License | What to read |
|---|---|---|---|
| [sys-clk](https://github.com/retronx-team/sys-clk) | `2.0.2` (`1fd95096eb08e21e390b50d8cc05223d0ebb6795`) | Beerware | `sysmodule/src/main.cpp` (inner heap, `__appInit`, service startup); `sysmodule/src/ipc_service.cpp` (the IPC server; `ipcServer*` comes from the project's own `sysmodule/lib/nxExt`, not from libnx); `sysmodule/perms.json` (npdm); `common/include/sysclk/ipc.h` and `common/src/client/ipc.c` (a client library shared by the overlay and the app); `overlay/src/` (Tesla-style overlay); `manager/` (Borealis app). This is the best single example of a sysmodule, overlay, and app working together. [ppkantorski/sys-clk](https://github.com/ppkantorski/sys-clk) is a fork whose overlay is rebuilt on libultrahand. |
| [sys-con](https://github.com/o0Zz/sys-con) | `2.1.2` (`fa499182a79aeb22cf029ace6dce81ef3464c768`) | GPL-3.0 | `src/app/main.cpp` (plain-libnx sysmodule init, including setting `hosversion` before `usbHsInitialize`); `src/app/usb_module.cpp` (USB host interfaces and events); `src/app/psc_module.cpp` (sleep/wake handling); `src/app/sys-con.json` (npdm). This is the maintained fork; the original `cathery/sys-con` has not been updated since 2024. |
| [ldn_mitm](https://github.com/spacemeowx2/ldn_mitm) | `v1.25.1` (`62eaf1d24e7bc7e01c4a938c9a3cce1b8d5e9726`) | GPL-2.0 | `ldn_mitm/source/ldnmitm_main.cpp` (libstratosphere startup and server manager); `ldn_mitm/source/ldnmitm_service.*` and `interfaces/` (declaring a mitm service and its interfaces); `ldn_mitm/res/app.json` (npdm); `overlay/source/ldn.c` and `main.cpp` (overlay talking to the sysmodule through the `ldnmitm` named port via `svcConnectToNamedPort`) |
| [MissionControl](https://github.com/ndeadly/MissionControl) | `v0.16.1` (`47e5d82ee8b7b0825ffe15ad5316028db44ec42a`) | GPL-2.0 | `mc_mitm/source/mcmitm_main.cpp` and `mcmitm_initialization.cpp` (startup order); `mc_mitm/source/bluetooth_mitm/` (a large real mitm module); `mc_mitm/mc_mitm.json` (npdm). It also uses exefs patches, which are firmware-version specific, so don't imitate those without a clear need. |
| [emuiibo](https://github.com/XorTroll/emuiibo) | `1.1.3` (`35641b69c1c3c969c1dcf01fab966be44f12072a`) | GPL-2.0 | The sysmodule is written in **Rust** (`emuiibo/src/`, using the `nx` crate). Read it only for how an `nfp` mitm is designed. For C/C++ readers, the useful part is `overlay/source/` (a Tesla-style overlay with translations and PNG rendering) and `overlay/source/emu/emu_Service.cpp` (the IPC client). |
| [Atmosphère](https://github.com/Atmosphere-NX/Atmosphere) | `1.12.2` (`4e3f37038d9e82dde7054897213ab32b2ecf651f`) | GPL-2.0 | `stratosphere/memlet/` (the smallest complete libstratosphere sysmodule: `memlet.json`, `source/memlet_main.cpp`, `source/memlet_service.*`); `stratosphere/ams_mitm/source/amsmitm_main.cpp` and `*_mitm/*_module.cpp` (how several mitm modules share one process). The `libraries/libstratosphere` headers define the framework the other mitm projects use. Building Atmosphère may need a newer libnx; see `environment-setup.md`. |

## Full Applications (NRO)

| Project | Ref checked | License | What to read |
|---|---|---|---|
| [ftpd](https://github.com/mtheall/ftpd) | `v3.2.1` (`d4050d3e39389329cfd571e5c4663aeb8a4c486a`) | GPL-3.0 | `source/switch/imgui_deko3d.cpp` and `imgui_nx.cpp` (a Dear ImGui backend on deko3d with libnx input); `source/switch/init.c` and `platform.cpp` (platform layer, network status); `source/ftpServer.cpp` and `ftpSession.cpp` (a non-blocking socket server). It also shows one codebase targeting Switch, 3DS, NDS, and Linux. |
| [JKSV](https://github.com/J-D-K/JKSV) | default branch `rewrite` (`d39fd80a208b7c802d12edb12f362506a0addb47`), no release tag | GPL-3.0 | `include/appstates/*.hpp` and the matching sources (a stack-based UI state machine); `include/StateManager.hpp`; the `Libraries/FsLib` submodule (wrapping libnx `fs` and save-data mounting). Read this before writing save-data tools. |
| [hb-appstore](https://github.com/fortheusers/hb-appstore) | `main` (`61d7ccb679b2d2ad97a604e10f70f553a757fb36`), no release tag | GPL-3.0 | `gui/*Screen.cpp` (screen structure on the `chesto` SDL2 UI library, in the `libs/chesto` submodule); `libs/get` (downloading and installing with libcurl). The same code also targets Wii U and PC. |

## UI Frameworks for NRO Applications

| Project | Ref checked | License | What to read |
|---|---|---|---|
| [Borealis (xfangfang fork)](https://github.com/xfangfang/borealis) | default branch `wiliwili` (`777840c342090154a469c134e4020e3cbbde4f3a`), no release tag | Apache-2.0 | `demo/src/` (activities, tabs, recycling lists); `library/include/borealis/core/` (`Application`, `Activity`, `View`, `Box`); `library/lib/platforms/switch/` (Switch backends for input, IME, audio, and fonts). It looks like the system settings UI and uses XML layouts. The original `natinusala/borealis` has not been updated since 2023; this fork is the one current apps use. |
| [Plutonium](https://github.com/XorTroll/Plutonium) | `master` (`c98c7e1837c76824b27284709c48429d1407e390`), no release tag | MIT | `example/source/Main.cpp` and `MainApplication.cpp`; `Plutonium/include/pu/ui/` (`Application`, `Layout`, `Dialog`, `Overlay`). A simpler SDL2-based UI library; MIT makes it the least restrictive to build on. |

## Choosing a Reference

| The user wants to… | Read first |
|---|---|
| Build a background service | sys-clk (plain libnx), or Atmosphère `memlet` (libstratosphere) |
| Intercept or extend a system service | ldn_mitm, then Atmosphère `ams_mitm` |
| Build an in-game overlay | libultrahand README and example, then Status-Monitor-Overlay |
| Pair an overlay with a sysmodule | sys-clk (`common/` client library, `overlay/`, `sysmodule/`) |
| Use USB host / controllers | sys-con |
| Build a multi-screen NRO app | Borealis demo, or JKSV / hb-appstore for whole-app structure |
| Use GPU UI with deko3d | ftpd's ImGui deko3d backend, plus the bundled deko3d examples |
