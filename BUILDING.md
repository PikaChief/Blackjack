# Building Blackjack on Windows

Use Visual Studio or Build Tools with the Desktop development with C++ tools,
the x86 and x64 compilers, and a Windows 10 or 11 SDK. The installer uses
Windows PowerShell 5.1 and Visual Studio Installer's vswhere.exe. Git and
access to the SDL repository are needed to initialize an empty submodule.

| Build host | Default toolset | Verification |
| --- | --- | --- |
| Visual Studio 2026 | v145 | Primary |
| Visual Studio 2022 | v143 | Test on a 2022 host |
| Visual Studio 2019 16.11 with updated C++ tools | v142 | Test on a 2019 host |

Blackjack requires C++20. From the repository root, run

```powershell
.\Blackjack\tools\install_sdl_visual_c.bat
```

Open `Blackjack.sln` and build the desired configuration. The solution's
`x86` maps to project platform `Win32`. SDL installation is a separate step.
The application copies the DLL to its output directory after linking.

## Selecting a toolset

`Blackjack/Toolset.props` uses the default platform toolset of the MSBuild
host. The installer queries the same project using installed MSBuild versions,
newest first. It checks both architectures before accepting a host.
When several versions are installed, use the Developer PowerShell for the
matching Visual Studio version to build the application. For example, to
select v143 explicitly on a host that supports it, run

```powershell
.\Blackjack\tools\install_sdl_visual_c.bat v143 --rebuild
if ($LASTEXITCODE -eq 0) {
    msbuild Blackjack.sln /t:Rebuild /p:PlatformToolset=v143 /p:Platform=x64 /p:Configuration=Debug
}
```

Substitute `v145` or `v142` as appropriate. An override applies to that
invocation only. An unavailable request fails without switching toolsets.
If the IDE still shows a previous value, reload the project and check for
configuration-specific overrides before retargeting.

## Rebuilding and verification

`--rebuild` forces MSBuild to clean and build the SDL2 and SDL2main targets
for all four configurations. Each successful build writes
`Dependencies/SDL/VisualC/<platform>/<configuration>/Blackjack-toolchain.json`.
Missing or changed records trigger a rebuild. Otherwise MSBuild checks for
changed inputs. A revision mismatch warns and uses the existing checkout.
The recorded commit does not describe uncommitted changes.

On each supported host, run the installer with `--rebuild`, repeat without
it, then rebuild Blackjack for Debug and Release on x86 and x64. Use
`/v:normal` to check the compiler path and `/std:c++20`. Verify each output
contains Blackjack.exe and SDL2.dll. Test Win32 startup and gameplay before
removing the SDL 2.0.20 linker workaround.
