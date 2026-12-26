#!/bin/bash

LAST_STATE=""

apply() {
    local state
    if /usr/bin/pmset -g ps | head -n 1 | grep -q "AC Power"; then
        state="ac"
    else
        state="battery"
    fi

    if [[ "$state" == "$LAST_STATE" ]]; then
        return
    fi
    LAST_STATE="$state"

    if [[ "$state" == "ac" ]]; then
        /usr/bin/pmset -a disablesleep 1
        /usr/bin/caffeinate -u -t 2 &
    else
        /usr/bin/pmset -a disablesleep 0
        if /usr/sbin/ioreg -r -k AppleClamshellState -d 4 | grep -q '"AppleClamshellState" = Yes'; then
            /usr/bin/pmset sleepnow
        fi
    fi
}

apply
/usr/bin/pmset -g pslog | while read -r _; do
    apply
done
