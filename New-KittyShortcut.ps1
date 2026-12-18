<#
.SYNOPSIS
Creates the Kitty WSL tmux Start menu shortcut and refreshes an existing taskbar copy.
.DESCRIPTION
Run from Windows PowerShell after installing WSLg, tmux and the official Kitty
binary bundle in ~/.local/kitty.app. Pin "Kitty WSL tmux" from Start on first use.
If PowerShell blocks the WSL network path, copy this script to Windows first.
.EXAMPLE
Copy-Item "\\wsl.localhost\Ubuntu\home\<user>\.config\nvim\New-KittyShortcut.ps1" $env:TEMP
& "$env:TEMP\New-KittyShortcut.ps1"
.EXAMPLE
.\New-KittyShortcut.ps1 -Distro Ubuntu-24.04
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [ValidatePattern('^[\w.-]+$')]
    [string]$Distro = 'Ubuntu'
)

$ErrorActionPreference = 'Stop'
$wslg = (Get-Command wslg.exe -CommandType Application).Source
$linuxHome = wsl.exe -d $Distro --exec printenv HOME
if ($LASTEXITCODE -ne 0 -or $linuxHome -notlike '/*') {
    throw "Could not determine the Linux home directory in $Distro."
}

$kitty = "$linuxHome/.local/kitty.app/bin/kitty"
foreach ($program in @($kitty, '/usr/bin/tmux')) {
    wsl.exe -d $Distro --exec test -x $program
    if ($LASTEXITCODE -ne 0) {
        throw "Missing executable in ${Distro}: $program"
    }
}

$pngPath = "\\wsl.localhost\$Distro$($linuxHome.Replace('/', '\'))\.local\kitty.app\share\icons\hicolor\256x256\apps\kitty.png"
$png = [IO.File]::ReadAllBytes($pngPath)
$icon = Join-Path $env:LOCALAPPDATA 'Kitty-WSL-tmux.ico'
# A single 256x256 PNG in an ICO container starts at byte 22.
$header = [byte[]](0,0,1,0,1,0,0,0,0,0,1,0,32,0) +
    [BitConverter]::GetBytes($png.Length) + [BitConverter]::GetBytes([int]22)
if ($PSCmdlet.ShouldProcess($icon, 'Write Kitty icon')) {
    [IO.File]::WriteAllBytes($icon, $header + $png)
}

$name = 'Kitty WSL tmux.lnk'
$links = @(Join-Path ([Environment]::GetFolderPath('Programs')) $name)
$pinned = Join-Path $env:APPDATA "Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar\$name"
if (Test-Path -LiteralPath $pinned) {
    $links += $pinned
}

# Use the GPU for Kitty without forcing the same driver on tmux and its children.
$arguments = '-d {0} --cd "~" -- /usr/bin/env GALLIUM_DRIVER=d3d12 "{1}" --start-as=maximized /usr/bin/env -u GALLIUM_DRIVER /usr/bin/tmux -L kitty new-session -A -s dev' -f $Distro, $kitty
$shell = New-Object -ComObject WScript.Shell
foreach ($path in $links) {
    if ($PSCmdlet.ShouldProcess($path, 'Create or update shortcut')) {
        $shortcut = $shell.CreateShortcut($path)
        $shortcut.TargetPath = $wslg
        $shortcut.Arguments = $arguments
        $shortcut.IconLocation = "$icon,0"
        $shortcut.Description = "Kitty on $Distro WSL - start or resume tmux dev"
        $shortcut.Save()
        Write-Output $path
    }
}
