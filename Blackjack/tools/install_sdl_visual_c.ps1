# Windows PowerShell 5.1+. Called by install_sdl_visual_c.bat.
$ErrorActionPreference = 'Stop'
trap { [Console]::Error.WriteLine("ERROR: $($_.Exception.Message)"); exit 1 }
$requested = ''
$rebuild = $false
foreach ($arg in $args) {
    if ($arg -eq '--rebuild') { $rebuild = $true }
    elseif (!$requested -and $arg -match '^v(142|143|145)$') { $requested = $arg.ToLowerInvariant() }
    else { throw 'Usage: install_sdl_visual_c.bat [v145|v143|v142] [--rebuild]' }
}

Set-Location (Join-Path $PSScriptRoot '..\..')
$sdl = 'Dependencies/SDL'
$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
if (!(Test-Path $vswhere)) { throw 'Install Visual Studio Installer with vswhere.exe.' }

function Get-BuildTools($engine, $platform) {
    $options = @('/nologo','/v:m','/t:InspectBlackjackToolset','/p:Configuration=Debug',"/p:Platform=$platform")
    if ($requested) { $options += "/p:PlatformToolset=$requested" }
    $output = & $engine Blackjack/Blackjack.vcxproj @options
    $line = $output | Where-Object { $_ -match '^\s*BJTOOLS\|' } | Select-Object -Last 1
    if ($LASTEXITCODE -or !$line) { throw ($output -join ' ') }
    $tag, $toolset, $version, $dir, $includes, $kits = $line.Trim() -split '\|'
    if ($requested -and $toolset -ne $requested) { throw "Resolved $toolset instead of $requested." }
    if ($toolset -eq 'v142' -and [version]$version -lt [version]'14.29.30133') {
        throw 'C++20 requires an updated VS 2019 16.11 toolset.'
    }
    $arch = if ($platform -eq 'Win32') { 'x86' } else { 'x64' }
    $bin = Join-Path $dir "bin\Hostx64\$arch"
    if ($includes -notmatch '\\Include\\(10\.0\.\d+\.\d+)\\um') { throw 'No Windows 10/11 SDK resolved.' }
    $sdk = $Matches[1]
    foreach ($file in "$bin\cl.exe","$bin\link.exe","$kits\Include\$sdk\um\Windows.h",
        "$kits\Lib\$sdk\um\$arch\kernel32.lib","$kits\Lib\$sdk\ucrt\$arch\ucrt.lib") {
        if (!(Test-Path -LiteralPath $file)) { throw "Missing $file" }
    }
    return [ordered]@{ Toolset=$toolset; Version=$version; Compiler="$bin\cl.exe"; SDK=$sdk; MSBuild=$engine }
}

# Avoid inheriting another developer shell's MSBuild targets when querying side-by-side installations.
foreach ($name in 'VisualStudioVersion','VSINSTALLDIR','VCTargetsPath','VCINSTALLDIR','VCToolsInstallDir','VCToolsVersion','WindowsSDKVersion','WindowsSdkDir') {
    [Environment]::SetEnvironmentVariable($name, $null, 'Process')
}
$selected = $null
$instances = & $vswhere -products '*' -version '[16.0,19.0)' -requires Microsoft.Component.MSBuild -format json |
    Out-String | ConvertFrom-Json
Write-Host "Requested toolset: $(if ($requested) { $requested } else { 'latest supported Visual Studio default' })"
foreach ($instance in ($instances | Sort-Object { [version]$_.installationVersion } -Descending)) {
    $engine = Join-Path $instance.installationPath 'MSBuild\Current\Bin\MSBuild.exe'
    Write-Host "Checking $($instance.displayName) $($instance.installationVersion) at $engine"
    try {
        $tools = @{}
        foreach ($platform in 'Win32','x64') {
            $tools[$platform] = Get-BuildTools $engine $platform
        }
        $selected = $engine
        break
    } catch { Write-Warning $_.Exception.Message }
}
if (!$selected) { throw 'No compatible MSBuild installation. Check the C++ toolset for both architectures and the Windows SDK.' }

$revision = 'unknown'
$git = Get-Command git.exe -ErrorAction SilentlyContinue
if (!(Test-Path "$sdl/VisualC/SDL.sln")) {
    if (!$git) { throw 'Git is required to initialize SDL.' }
    if ((Test-Path $sdl) -and (Get-ChildItem -Force $sdl | Select-Object -First 1)) { throw 'Existing SDL checkout is incomplete. Inspect local changes before restoring it.' }
    & git submodule update --init --checkout -- $sdl
    if ($LASTEXITCODE) { throw 'SDL initialization failed. Check Git and repository access.' }
}
if (!(Test-Path "$sdl/include/SDL.h")) { throw 'Missing Dependencies/SDL/include/SDL.h.' }
if ($git -and (Test-Path "$sdl/.git")) {
    $expected = & git rev-parse ":$sdl"
    $head = & git -C $sdl rev-parse HEAD
    if ($head) { $revision = $head }
    if ($expected -and $head -and $expected -ne $head) {
        Write-Warning "Expected SDL $expected, found $head. Building the existing checkout without switching revisions."
    }
    if (!$expected -or !$head) { Write-Warning 'Could not compare SDL revisions.' }
} else { Write-Warning 'SDL revision check unavailable. Using existing sources.' }
Write-Host "SDL revision: $revision"

$originalLink = $env:LINK
foreach ($platform in 'Win32','x64') {
    $info = $tools[$platform]
    $env:LINK = $originalLink
    # SDL 2.0.20 disables default libraries. Keep its x86 conversion helper alias
    # until a clean Win32 link and runtime test confirm it can be removed.
    if ($platform -eq 'Win32') { $env:LINK = "$originalLink /alternatename:__ftol2=__ftol" }
    Write-Host "$platform $($info.Toolset) MSVC $($info.Version) SDK $($info.SDK) compiler $($info.Compiler)"
    foreach ($config in 'Debug','Release') {
        $out = "$sdl/VisualC/$platform/$config"
        $record = "$out/Blackjack-toolchain.json"
        $info['SDL'] = $revision
        $json = $info | ConvertTo-Json
        $previous = if (Test-Path $record) { (Get-Content $record -Raw).Trim() }
        $target = if ($rebuild -or $previous -ne $json.Trim()) { 'Rebuild' } else { 'Build' }
        Write-Host "$target SDL $platform $config"
        # A failed or interrupted build must not leave a stale success record.
        if (Test-Path -LiteralPath $record) { Remove-Item -LiteralPath $record }
        # Solution-level Build targets use the bare project names.
        $projects = if ($target -eq 'Build') { 'SDL2;SDL2main' } else { 'SDL2:Rebuild;SDL2main:Rebuild' }
        $options = @(
            '/nologo', '/v:minimal', "/t:$projects",
            "/p:Platform=$platform", "/p:Configuration=$config",
            "/p:PlatformToolset=$($info.Toolset)", "/p:VCToolsVersion=$($info.Version)",
            "/p:WindowsTargetPlatformVersion=$($info.SDK)", '/p:PreferredToolArchitecture=x64'
        )
        & $selected "$sdl/VisualC/SDL.sln" @options
        if ($LASTEXITCODE) { throw "SDL failed for $platform $config." }
        foreach ($file in 'SDL2.dll','SDL2.lib','SDL2main.lib') {
            if (!(Test-Path "$out/$file")) { throw "Missing $out/$file" }
        }
        Set-Content -LiteralPath $record -Value $json -Encoding UTF8
    }
}
Write-Host 'SDL is ready for Blackjack.'
