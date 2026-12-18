# AMD Clean Install

A one-file Windows script that does a **clean AMD graphics driver install** for you:
it downloads [DDU](https://www.wagnardsoft.com/) and the AMD Adrenalin driver, removes the old driver,
restarts the PC, and installs the new driver by itself after you log in.

> Unofficial. Not affiliated with or endorsed by AMD or Wagnardsoft (DDU).
> Use at your own risk - see [Safety](#safety).

## Use
1. Save your work and close games.
2. Double-click `GPU_Clean_Install.bat` and allow the admin prompt.
3. Wait. It downloads everything, removes the old driver and restarts the PC.
4. Log in normally after the restart and leave the PC alone for a few minutes
   (the screen may flicker while the driver installs).
5. Restart once more when it says **Done**.

## Requirements
- Windows 10 / 11 with an AMD graphics card
- Internet connection
- `curl` (built into Windows 10 1803 and newer). `winget` is only used as a fallback to get DDU.

## What it does
**Stage 1** (when you double-click it)
1. Asks for admin rights.
2. Gets DDU (downloads and installs it silently, or uses the copy you already have).
3. Downloads the AMD driver to `AMD_driver.exe` next to the script (skipped if the file is already there).
4. Creates a scheduled task called `AMDDriverInstall` that runs stage 2 at your next login.
5. Runs DDU silently to remove the AMD driver and restarts the PC.

**Stage 2** (automatic, after the restart and login)
1. Waits 20 seconds, then runs `AMD_driver.exe -install`.
2. Deletes the `AMDDriverInstall` scheduled task.

## Updating the driver version
The driver download links are written near the top of `GPU_Clean_Install.bat` (the `drivers.amd.com` lines).
AMD releases new versions often, so those links can go out of date.
If the download fails you can either edit the links, or download the driver yourself from
amd.com, rename it to `AMD_driver.exe`, and put it in the same folder as the script. The script will use it.

## Safety
- **This removes your current AMD driver and restarts your PC.** Save your work first.
  Your Adrenalin settings and profiles will be reset.
- The script downloads and runs programs with administrator rights. It only contacts
  `drivers.amd.com` and `wagnardsoft.com` (and `winget` as a fallback). Read the script before you run it.
- It does **not** check file hashes or signatures of what it downloads.
- Keep the script in a folder you won't move before the restart, because the scheduled task points to its location.
- Make a restore point or back up important files first if you are worried.
- Provided as is, with no warranty.

## Troubleshooting
- **Stage 2 never ran:** run `GPU_Clean_Install.bat stage2` as administrator,
  or install `AMD_driver.exe` by hand.
- **Leftover scheduled task:** run `schtasks /delete /tn "AMDDriverInstall" /f` in an admin Command Prompt.
- **"Could not get DDU":** check your internet, or install DDU yourself from wagnardsoft.com and run the script again.

## License
Public domain (Unlicense) - no copyright, free for anyone to use. See `LICENSE`.
