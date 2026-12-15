# GINGR V2.2

GINGR is an independent fork of VODKA/LARP focused on performance, stability, and ease of use.

## Installation

1. Extract the package into a folder.
2. If using the source edition, double-click `BUILD-GINGR.cmd` and approve any missing build dependencies. Wait for compilation to finish.
3. Run `dist/GINGR-V2-Setup.exe`. If using a precompiled release, run its installer directly. Alternatively, extract the portable release and open `GINGR.exe`.
4. Open GINGR and use PC Setup / Runtimes to install any missing runtime resources.
5. Select your own compatible `game_scarlett_master.exe`, choose a graphics preset, and click **Prepare & Play**.

## Build options

| File | Description |
| --- | --- |
| `BUILD-FAST.cmd` | Fastest compilation profile. Intended for development, troubleshooting, and testing. Uses 16 code generation units with link-time optimization disabled. |
| `BUILD-GINGR.cmd` | Recommended for most users. Balances compilation time and runtime optimization using Thin LTO and 8 code generation units. |
| `BUILD-MAXIMUM.cmd` | Uses the original upstream runtime optimization approach: Fat LTO and 1 code generation unit. Takes longer to compile and may improve gameplay performance. |
| `PACKAGE-GINGR.cmd` | Regenerates the installer using an existing compatible Balanced build without recompiling. |

All three build profiles use release optimization. Maximum does not guarantee higher FPS. Actual performance depends on hardware and workload.

The first build may take considerable time, especially during GPU, shader, and HLE compilation. Keep the extracted folder and its `target` directory to speed up subsequent builds. Do not interrupt compilation solely because the progress indicator appears stationary.

## In-game controls

- **F9:** Cycle the performance overlay.
- **F10:** Open in-game settings.

## Logs and diagnostics

### Build or installation problems

- Open the `build-logs` folder in the extracted source directory.
- Locate the newest `build-*.log` file. It contains the build transcript and any reported errors.
- For slow compilation, also check for Cargo timing reports (`cargo-timings.html`) under the `target` directory and its profile-specific subdirectories.
- Include the complete relevant log, not just the final error message.

### Gameplay, crashes, or performance problems

1. Reproduce the issue in GINGR.
2. Open **Logs > Open Logs Folder** in the launcher to locate `launcher.log`.
3. Use **Logs > Copy diagnostics** to copy the available diagnostic report.
4. For repeatable GPU crashes, enable **Settings > Advanced > GPU crash details**, reproduce the crash, and collect the logs. Disable this option afterward to avoid unnecessary overhead.
5. For performance issues, include an F9 overlay screenshot showing FPS and frame times, if possible.

## Reporting an issue on GitHub

Open the GINGR repository on GitHub, select **Issues > New issue**, and search existing issues before submitting a new report.

Include the following information:

- GINGR version and build profile (Fast, Balanced, or Maximum).
- Windows version, CPU, GPU, VRAM, RAM, and graphics driver version.
- Graphics preset, resolution, upscaler, frame generation, and any enabled mods.
- A short description of the problem, expected behavior, and steps to reproduce it.
- Whether the issue occurs consistently or intermittently.
- Relevant build logs or launcher diagnostics, attached to the issue or pasted into a code block.
- Screenshots or performance measurements, if relevant.

Review logs before posting publicly. Remove personal information, usernames, sensitive file paths, credentials, and tokens. Do not upload proprietary game files, saves containing personal information, or other copyrighted game assets.

## Disclaimer

GINGR is an independent fork of VODKA/LARP. It is not affiliated with, endorsed by, or sponsored by Rockstar Entertainment, Rockstar Games, or Take-Two Interactive.

No proprietary game files are included or distributed. Users must supply their own lawfully obtained compatible game files and comply with applicable laws and license terms.

See `LICENSE` and `UPSTREAM-README.md` for open-source licensing and upstream attribution.
