# Shows a red tray icon while the default recording device is muted.

# Log to %LOCALAPPDATA%\MicIndicator.log. "Started" with no "Stopped" after it means the process was killed or crashed.
$log = "$env:LOCALAPPDATA\MicIndicator.log"
if ((Test-Path $log) -and (Get-Item $log).Length -gt 1MB) { Remove-Item $log }
function Write-Log($msg) { Add-Content $log "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') [$PID] $msg" }
trap { Write-Log "Fatal: $_"; break }

Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Import-Module AudioDeviceCmdlets -ErrorAction Stop

# Only one copy at a time: quit if another one is already running.
$mutex = New-Object System.Threading.Mutex($false, 'Local\MicIndicator')
if (-not $mutex.WaitOne(0)) { Write-Log 'Already running, exiting'; exit }
Write-Log 'Started'

$icon = New-Object System.Windows.Forms.NotifyIcon
# Draw a white microphone with a slash on a red circle.
$bmp = New-Object System.Drawing.Bitmap 32, 32
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'
$g.FillEllipse([System.Drawing.Brushes]::Red, 0, 0, 31, 31)
$pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::White), 2.5
$g.FillRectangle([System.Drawing.Brushes]::White, 12, 7, 8, 8)               # mic head
$g.FillEllipse([System.Drawing.Brushes]::White, 12, 4, 8, 6)                 # rounded top
$g.FillEllipse([System.Drawing.Brushes]::White, 12, 12, 8, 6)                # rounded bottom
$g.DrawArc($pen, 8, 8, 16, 14, 0, 180)                                       # holder
$g.DrawLine($pen, 16, 22, 16, 26)                                            # stand
$g.DrawLine($pen, 11, 26, 21, 26)                                            # base
$slash = New-Object System.Drawing.Pen ([System.Drawing.Color]::Red), 5
$g.DrawLine($slash, 7, 6, 25, 26)                                            # red gap
$g.DrawLine($pen, 7, 6, 25, 26)                                              # white slash
$g.Dispose()
$icon.Icon = [System.Drawing.Icon]::FromHandle($bmp.GetHicon())
$icon.Text = 'Microphone muted'

# Right-click the icon -> Exit.
$menu = New-Object System.Windows.Forms.ContextMenuStrip
[void]$menu.Items.Add('Exit', $null, { $icon.Visible = $false; [System.Windows.Forms.Application]::Exit() })
$icon.ContextMenuStrip = $menu

# Check the mute state twice a second, so any way of muting is picked up.
$timer = New-Object System.Windows.Forms.Timer
$timer.Interval = 500
$script:lastTick = Get-Date
$script:lastError = $null
$timer.Add_Tick({
    # A long gap between ticks means the PC was asleep.
    $gap = ((Get-Date) - $script:lastTick).TotalSeconds
    if ($gap -gt 60) { Write-Log "Resumed after $([int]$gap)s gap (sleep?)" }
    $script:lastTick = Get-Date
    # The mic can vanish for a moment (wake from sleep, USB replug): log it once and keep going.
    try {
        $icon.Visible = [bool](Get-AudioDevice -RecordingMute)
        if ($script:lastError) { Write-Log 'Mic readable again'; $script:lastError = $null }
    } catch {
        if ("$_" -ne $script:lastError) { Write-Log "Mute check failed: $_"; $script:lastError = "$_" }
    }
})
$timer.Start()

[System.Windows.Forms.Application]::add_ThreadException({ Write-Log "Unhandled: $($_.Exception)" })
try { [System.Windows.Forms.Application]::Run() } finally { Write-Log 'Stopped' }
