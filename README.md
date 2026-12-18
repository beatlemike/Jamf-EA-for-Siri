<img src="Is%20Siri%20Disabled%20Icon.png" alt="Is Siri Disabled" width="128">

# Siri EA
![platform][platform-Jamf-shield] ![language][language-zshell-shield]

**macOS** extension attribute for use in **Jamf** that reports whether Siri is enabled for the logged-in user.

---

## Overview

| Script | Reads Siri Status | Caches Last State | Reports With No User Logged In | Jamf Parameters | Log File |
|--------|-------------------|-------------------|--------------------------------|-----------------|----------|
| [Siri EA](Siri%20EA.zsh) | ✅ | ✅ | ✅ | ❌ | ❌ |

---

## Table of Contents

- [What It Does](#what-it-does)
- [Where It Looks](#where-it-looks)
- [How It Works](#how-it-works)
- [Usage](#usage)
- [Notes for Developers](#notes-for-developers)

---

## What It Does

- Checks the logged-in user's Siri preference
- Returns `Enabled` or `Disabled` to Jamf Pro
- Caches the last known state on the Mac computer
- Returns the cached state when no user is logged in

---

## Where It Looks

**Siri preference:**
```
/Users/<logged-in user>/Library/Preferences/com.apple.Siri.plist
```

**Key read:**
- `StatusEnabled`

**Cache file:**
```
/Library/Application Support/JAMF/ORG/Siri/com.example.siri_state.txt
```

---

## How It Works

1. **Find the Logged-In User**
   - Gets the console user with `stat -f %Su /dev/console`
   - Treats `root`, `loginwindow`, or a blank result as no user logged in

2. **Read Siri Status**
   - Reads `StatusEnabled` from the user's `com.apple.Siri.plist`
   - `1` returns `Enabled`
   - Anything else, including a missing plist or key, returns `Disabled`

3. **Cache the State**
   - Creates the cache folder if it doesn't exist
   - Writes the latest result to the cache file

4. **Fall Back When No One Is Logged In**
   - Returns the cached result if the cache file exists
   - Returns a blank result if there's no cache yet

---

## Usage

Intended to be deployed as a Jamf Pro extension attribute:

- Data type: String
- Input type: Script
- Runs as `root` during inventory update
- Possible results: `Enabled`, `Disabled`, or blank
- No Jamf script parameters required

---

## Notes for Developers

- Reads the plist directly as `root` with `defaults read`, so there's no `sudo -u` to the user
- A blank result means no user has logged in since the EA was first run, so there's no cache yet
- The cached state can be out of date if Siri was changed and no inventory update ran while that user was logged in

[platform-Jamf-shield]: https://img.shields.io/badge/platform-Jamf-blue
[language-zshell-shield]: https://img.shields.io/badge/language-zshell-green