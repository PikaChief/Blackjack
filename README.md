# Blackjack

A Windows console game written in C++20. Play against the dealer, place bets,
and choose whether to hit, stand, or double down. The game briefly opens an
SDL2 test window at startup. **Use the console to play** after that window closes.

**New to Git or GitHub?** Follow [Getting started with Git](GIT.md) to
download Blackjack using PowerShell or Visual Studio 2026. The guide walks
you through downloading SDL2 and brings you back here to run the game.

## 1. Set up Visual Studio

**Visual Studio Community 2026** is the recommended development environment.
The tested setup uses MSVC v145 (14.52.37025) and Windows SDK 10.0.28000.0.
Debug and Release builds passed for both x64 and x86.

1. Install [Git for Windows](https://git-scm.com/download/win) and make sure
   `git --version` works in a new PowerShell window.
2. Open [Visual Studio Installer](https://visualstudio.microsoft.com/downloads/).
   Install Community 2026, or choose **Modify** for an existing installation.
3. Select **Desktop development with C++**. See additional workflow components below.
   Also get **Game development with C++**, **Linux, Mac, and embedded development 
   with C++**, and the rest of the recommended components. In the installation details,
   include MSBuild, the MSVC v145 **x64 and x86** build tools, and a Windows
   SDK. Choose Windows 11 SDK 10.0.28000.0 to match the tested setup.
4. Finish the installation. The SDL installer uses Windows PowerShell 5.1
   (`powershell.exe`) and the `vswhere.exe` supplied by Visual Studio Installer.

### Recommended optional workloads and components

These choices reflect the broader development setup, so I'd recommend them anyways.
You can also skip all of them for a standard Blackjack build.

| Workload or component | When to include it |
| --- | --- |
| C++ AddressSanitizer, diagnostic tools, and Build Insights | Recommended for debugging memory issues, profiling, and investigating slow builds. |
| Game development with C++ | Useful for graphics work. The current game does not use Unreal Engine integration, its debugger, or HLSL tools. |
| CMake tools, vcpkg, Google Test and Boost.Test adapters | Useful for other build systems, package management, or future tests. This solution builds SDL from source with MSBuild. |
| MSVC v143 x64/x86 and Windows 11 SDK 10.0.26100.0 | Useful for older projects. Only one compatible SDK is needed. Verify v143 resolves before requesting it. |
| Linux and embedded development with C++ | For remote Linux or embedded work. This repository's build scripts target Windows. |
| ATL, C++/CLI, .NET, web tooling, and GitHub Copilot | For other projects or personal IDE preferences. |

## 2. Clone the repository and build SDL2

Prefer a graphical interface? Follow the [Visual Studio cloning steps](GIT.md#option-b-visual-studio-2026)
instead of running the clone commands below.

In PowerShell, run these commands from the directory where you keep projects.
If you already have a checkout, open its root directory and run only the
installer command.

```powershell
git clone --recurse-submodules https://github.com/PikaChief/Blackjack.git
cd Blackjack
.\Blackjack\tools\install_sdl_visual_c.bat
```

The installer builds the pinned SDL **2.0.20** submodule in
`Dependencies/SDL`. It initializes an empty checkout if needed, which requires
network access. No separate SDL download is needed. It builds both Win32 and
x64 in Debug and Release, even if you only plan to play the x64 build.

Wait for **SDL is ready for Blackjack.** before continuing. SDL installation
is a separate step and does not run automatically when you build the game.

## 3. Build and play

Open [Blackjack.sln](Blackjack.sln) in Visual Studio. Select **Debug** and
**x64**, then press **Ctrl+F5** to build and run, or **F5** to debug.
Leave **Platform Toolset** inherited so the project uses the active Visual
Studio version's default compiler.

Alternatively, open **Developer PowerShell for VS 2026** in the repository
root and run the following commands.

```powershell
msbuild .\Blackjack.sln /p:Configuration=Debug /p:Platform=x64
if ($LASTEXITCODE -eq 0) { .\x64\Debug\Blackjack.exe }
```

Enter a single-word name and a numeric bet. Type an uppercase letter and
press Enter at each prompt.

| Input | Action |
| --- | --- |
| `H` | Hit |
| `S` | Stand |
| `D` | Double down when offered |
| `Y` / `N` | Answer the insurance or play-again prompt |

## Troubleshooting

- **MSB8020 or “v143 (not installed)”** — Reload the project and check
  **Project Properties → General → Platform Toolset** for a hardcoded
  override. On VS 2026, use the inherited default (v145). Then run
  `.\Blackjack\tools\install_sdl_visual_c.bat --rebuild` and rebuild the solution.
- **Missing SDL.h or SDL2.lib** — Run the installer from the repository root
  and check its first error. Both compiler architectures must be available.
- **Missing SDL2.dll** — Build the solution again. The post-build step
  copies the matching DLL beside `Blackjack.exe`. Keep the two files together.
- **SDL revision warning** — The installer preserves the current checkout.
  Check `git submodule status` and `git -C Dependencies/SDL status` before
  switching revisions so you can save any local changes.

See [BUILDING.md](BUILDING.md) for explicit toolset overrides, clean rebuilds,
and compiler records. Visual Studio 2022 (v143) and 2019 16.11 (v142) are
compatibility targets. The current C++20 configuration has been tested on
Visual Studio 2026 only.
