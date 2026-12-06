# Mute Mic Windows

Mute your microphone with one shortcut and see at a glance that it's muted.

<img src="icon.png" width="64" alt="Muted mic tray icon">

- **Toggle Mic**: a shortcut (with an optional hotkey) that mutes and unmutes your default microphone.
- **Mic Indicator**: a red tray icon that shows while the mic is muted, however it was muted (the shortcut, Windows settings, another app).

## Install

Requires Windows 10/11 and Windows PowerShell 5.1 (built in). No admin rights needed.

### 1. Get the files

Clone the repo, or download it as a ZIP (green **Code** button > **Download ZIP**) and extract it. Put the folder somewhere permanent, for example `C:\Tools\Mute_Mic_Windows`: the shortcuts point to this folder, so if you move it later, run the installer again.

```powershell
git clone <this repo> C:\Tools\Mute_Mic_Windows
```

If you downloaded the ZIP, unblock the scripts once so Windows doesn't treat them as untrusted:

```powershell
Get-ChildItem C:\Tools\Mute_Mic_Windows\*.ps1 | Unblock-File
```

### 2. Run the installer

Open PowerShell and run:

```powershell
cd C:\Tools\Mute_Mic_Windows
powershell -ExecutionPolicy Bypass -File .\Install.ps1 -Hotkey "Ctrl+Alt+M"
```

This:

- installs [AudioDeviceCmdlets](https://github.com/frgnca/AudioDeviceCmdlets) if it's missing (if PowerShell asks about NuGet or an untrusted repository, answer **Y**)
- puts a **Toggle Mic** shortcut in your Start menu (not on the desktop) with the hotkey you chose
- starts the indicator now and at every login

Pick any hotkey you like, or leave out `-Hotkey` and set one later (Win+R > `shell:programs` > right-click **Toggle Mic** > Properties > Shortcut key).

### 3. Activate the hotkey

Sign out and back in once (or restart). Windows only picks up hotkeys from new shortcuts after that.

### 4. Test it

Press your hotkey: the red mic icon appears in the tray. Press it again: the icon goes away.

Windows 11 may hide the icon in the tray overflow (`^`). To keep it visible: Settings > Personalization > Taskbar > Other system tray icons > turn on **Windows PowerShell**.

## Troubleshooting

- **The hotkey does nothing:** sign out and back in. Check that **Toggle Mic** exists in Win+R > `shell:programs`, and that no other shortcut or app uses the same keys.
- **"Running scripts is disabled on this system":** start scripts with `powershell -ExecutionPolicy Bypass -File <script>`, or allow local scripts for your user once: `Set-ExecutionPolicy RemoteSigned -Scope CurrentUser`.
- **"The argument to the -File parameter does not exist":** check the path, and that the filename has no hidden characters (rename the file by retyping its name).
- **The indicator stopped showing:** check `%LOCALAPPDATA%\MicIndicator.log`. It records start, stop, sleep/wake, errors reading the mic and startup failures. A `Started` line with no `Stopped` after it means the process was killed or crashed.
- **Something else fails:** run `.\ToggleMic.ps1` or `.\MicIndicator.ps1` from the project folder in PowerShell to see the error message.

## Stop or uninstall

- **Stop the indicator:** mute the mic, right-click the red icon > **Exit**.
- **Uninstall:** delete `Toggle Mic.lnk` from your Start menu folder (Win+R > `shell:programs`) and `Mic Indicator.lnk` from your Startup folder (Win+R > `shell:startup`).

## Files

| File | What it does |
|---|---|
| `ToggleMic.ps1` | Toggles mute on the default recording device |
| `MicIndicator.ps1` | Tray icon shown while muted; checks twice a second; only one copy runs at a time |
| `Install.ps1` | Installs the dependency and creates the shortcuts |

## License

MIT, see [LICENSE](LICENSE).
