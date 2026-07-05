# Windows 11 Battery Alert

Reminds you with a sound + popup notification when:
- Battery drops to **50% or below** while unplugged (plug in your charger)
- Battery hits **100%** while plugged in (unplug your charger)

Built for laptops with a degraded battery (lower real capacity than design capacity), where waiting until the standard 20% low-battery warning is too late and can cause sudden shutdowns.

## Why 50% instead of the default 20%

If your battery's Full Charge Capacity is significantly below its Design Capacity (check with `powercfg /batteryreport`), the reported percentage becomes unreliable near the low end. Raising the threshold to 50% gives more real-world warning time before a sudden shutdown.

## Files

- `BatteryAlert.ps1` — checks battery state and fires the notification
- `BatteryAlert.vbs` — launches the PowerShell script completely invisibly (no flashing console window)

## Setup — Step by Step

### 1. Create the script folder and file

1. Create a folder: `C:\Scripts`
2. Open Notepad
3. Paste the contents of `BatteryAlert.ps1` (from this repo)
4. File → Save As
5. Save as type: **All Files**
6. File name: `C:\Scripts\BatteryAlert.ps1`
7. Save

### 2. Create the silent launcher

1. Open a new Notepad window
2. Paste the contents of `BatteryAlert.vbs` (from this repo)
3. File → Save As
4. Save as type: **All Files**
5. File name: `C:\Scripts\BatteryAlert.vbs`
6. Save

### 3. Open Task Scheduler

1. Press `Win + R`
2. Type `taskschd.msc`
3. Press Enter

### 4. Create the task

1. In the right panel, click **Create Task** (not "Create Basic Task")
2. **General tab:**
   - Name: `Battery Alert`
   - Check **"Run only when user is logged on"**

### 5. Set the trigger

1. Go to the **Triggers** tab
2. Click **New**
3. "Begin the task": **At log on**
4. Check **"Repeat task every"** → set to **5 minutes**
5. "for a duration of": **Indefinitely**
6. Click **OK**

### 6. Set the action

1. Go to the **Actions** tab
2. Click **New**
3. Program/script: `wscript.exe`
4. Add arguments: `"C:\Scripts\BatteryAlert.vbs"`
5. Click **OK**

### 7. Set conditions

1. Go to the **Conditions** tab
2. Uncheck **"Start the task only if the computer is on AC power"**
3. Click **OK** to save the whole task
4. Enter your Windows password if prompted (required because of "Run only when user is logged on")

### 8. Enable task history (optional, for debugging)

1. Click **Task Scheduler Library** in the left panel
2. In the right Actions panel, click **Enable All Tasks History**

### 9. Test it

The trigger only starts counting after an actual log-on event, so restart or log out/in once after creating the task.

To test immediately without waiting:
1. Right-click **Battery Alert** in the task list → **Run**
2. Check the **History** tab of the task for "Task Started / Completed" entries

To force a test regardless of current battery level, temporarily edit `$lowThreshold` in `BatteryAlert.ps1` to a number above your current battery percentage, save, then run the task manually. Change it back to `50` afterward.

## Behavior notes

- **Low battery alert**: fires once when you drop to the threshold or below while unplugged, then stays silent until you plug in and go back above the threshold (won't spam every 5 minutes).
- **Full battery alert**: fires every single cycle (every 5 minutes) as long as you remain plugged in at 100%, until you unplug.

To make the low-battery alert repeat every cycle too (instead of once), remove `and $lastState -ne "low"` from the low-battery condition in the script.

## Troubleshooting

- **No notification at all**: run `C:\Scripts\BatteryAlert.ps1` directly in an admin PowerShell window to see errors directly, instead of relying on Task Scheduler's result codes.
- **Task shows result code `0x41303`**: this just means the task is currently running, not an error.
- **A PowerShell window briefly flashes every 5 minutes**: this is fixed by using `wscript.exe` + the `.vbs` launcher instead of calling `powershell.exe` directly from Task Scheduler.
- **Alert doesn't fire even though conditions seem right**: check `$env:TEMP\battery_alert_state.txt` — it stores the last alert state (`low`, `full`, or empty) to prevent repeat spam. Delete it to reset.
- **Confirm current battery state manually:**
  ```powershell
  $battery = Get-WmiObject -Class Win32_Battery
  $battery.EstimatedChargeRemaining   # current percent
  $battery.BatteryStatus              # 1 = discharging, 2 = charging
  ```

## Checking battery health

```
powercfg /batteryreport /output "$env:USERPROFILE\Desktop\battery_report.html"
```

Run this in an **elevated (Administrator)** PowerShell window — running it as a normal user can silently fail to write the file.

Open the generated report and compare:
- **Design Capacity** — what the battery was rated for when new
- **Full Charge Capacity** — what it can actually hold now

A large gap between the two (e.g. 50% or more) indicates significant battery wear, and no script can fully compensate for that — a hardware battery replacement is the real fix at that point.
