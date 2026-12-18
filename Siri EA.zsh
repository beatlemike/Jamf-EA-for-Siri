#!/bin/zsh --no-rcs

####################################################################################################
#
# Siri EA
#
####################################################################################################
#
# Description
#
#   Reports whether Siri is Enabled or Disabled for the logged-in user. Caches the last known
#   state so the EA still returns a value when no one is logged in.
#
####################################################################################################
#
# HISTORY
#
#   Version 1.0.0, 12.17.2026, Mike Fredette (@beatlemike)
#
####################################################################################################

####################################################################################################
#
# Do The Thing
#
####################################################################################################

# Where we stash the last known Siri state
cache_dir="/Library/Application Support/JAMF/ORG/Siri"
cache_file="$cache_dir/com.example.siri_state.txt"

# Who's at the console?
logged_in_user=$(/usr/bin/stat -f %Su /dev/console)

# Only check Siri if a real user is logged in
if [[ "$logged_in_user" != "root" && "$logged_in_user" != "loginwindow" && -n "$logged_in_user" ]]; then

    # Path to the user's Siri preference plist
    siri_plist="/Users/$logged_in_user/Library/Preferences/com.apple.Siri.plist"

    # Read Siri's status if the plist exists, otherwise leave it blank
    if [[ -f "$siri_plist" ]]; then
        siri_status=$(/usr/bin/defaults read "$siri_plist" StatusEnabled 2>/dev/null)
    else
        siri_status=""
    fi

    # 1 means Siri is on, anything else counts as off
    if [[ "$siri_status" == "1" ]]; then
        result="Enabled"
    else
        result="Disabled"
    fi

    # Make sure the cache folder exists and save the latest state
    /bin/mkdir -p "$cache_dir"
    echo "$result" > "$cache_file"

else

    # No user logged in, so fall back to the cached state if we have one
    if [[ -f "$cache_file" ]]; then
        result=$(/bin/cat "$cache_file")
    else
        # No user and no cache, so report blank
        result=""
    fi

fi

####################################################################################################
#
# Exit
#
####################################################################################################

echo "<result>${result}</result>"