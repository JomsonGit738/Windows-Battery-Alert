$lowThreshold = 50
$stateFile = "$env:TEMP\battery_alert_state.txt"
$battery = Get-WmiObject -Class Win32_Battery
$percent = $battery.EstimatedChargeRemaining
$charging = $battery.BatteryStatus -eq 2

$lastState = ""
if (Test-Path $stateFile) { $lastState = Get-Content $stateFile }

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName PresentationCore

function Notify($title, $message) {
    [System.Media.SystemSounds]::Exclamation.Play()
    Start-Sleep -Milliseconds 300
    [System.Media.SystemSounds]::Exclamation.Play()
    $notify = New-Object System.Windows.Forms.NotifyIcon
    $notify.Icon = [System.Drawing.SystemIcons]::Warning
    $notify.Visible = $true
    $notify.BalloonTipTitle = $title
    $notify.BalloonTipText = $message
    $notify.ShowBalloonTip(8000)
    Start-Sleep -Seconds 9
    $notify.Dispose()
}

if (-not $charging -and $percent -le $lowThreshold) {
    Notify "Battery Low" "Battery at $percent%. Plug in your charger."
    Set-Content $stateFile "low"
}
elseif ($charging -and $percent -ge 100) {
    Notify "Battery Full" "Battery at 100%. Unplug your charger."
    Set-Content $stateFile "full"
}
elseif ($percent -gt $lowThreshold -and $percent -lt 100) {
    Set-Content $stateFile ""
}