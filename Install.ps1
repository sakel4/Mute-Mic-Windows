# Sets up Mute Mic for the current user:
#  - installs the AudioDeviceCmdlets module if it is missing
#  - creates a "Toggle Mic" shortcut in the Start menu (optionally with a hotkey)
#  - starts the mute indicator now and at every login
#
# Usage:  powershell -ExecutionPolicy Bypass -File Install.ps1 [-Hotkey "Ctrl+Alt+M"]
param([string]$Hotkey)

if (-not (Get-Module -ListAvailable AudioDeviceCmdlets)) {
    Write-Host 'Installing AudioDeviceCmdlets...'
    Install-Module AudioDeviceCmdlets -Scope CurrentUser -Force
}

$ps    = "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe"
$shell = New-Object -ComObject WScript.Shell

function New-Shortcut($Path, $Script) {
    $lnk = $shell.CreateShortcut($Path)
    $lnk.TargetPath       = $ps
    $lnk.Arguments        = "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$PSScriptRoot\$Script`""
    $lnk.WorkingDirectory = $PSScriptRoot
    $lnk.IconLocation     = "$env:WINDIR\System32\SndVol.exe,0"
    $lnk
}

$toggle = New-Shortcut "$([Environment]::GetFolderPath('Programs'))\Toggle Mic.lnk" 'ToggleMic.ps1'
if ($Hotkey) { $toggle.Hotkey = $Hotkey }
$toggle.Save()

$startup = New-Shortcut "$([Environment]::GetFolderPath('Startup'))\Mic Indicator.lnk" 'MicIndicator.ps1'
$startup.Save()

Start-Process $ps -ArgumentList $startup.Arguments -WindowStyle Hidden

Write-Host 'Done. "Toggle Mic" is in your Start menu and the indicator is running.'
if (-not $Hotkey) { Write-Host 'To add a hotkey: Start menu > All apps > Toggle Mic > right-click > Open file location > Properties > Shortcut key.' }
