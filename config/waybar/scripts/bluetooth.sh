#!/usr/bin/env bash
# Waybar Bluetooth module
#
#   bluetooth.sh status   -> JSON for Waybar (icon, connected device, battery)
#   bluetooth.sh toggle   -> connect / disconnect your headphones
#   bluetooth.sh menu     -> wofi menu: paired devices, power, pair new
#   bluetooth.sh power    -> turn the adapter on / off

HEADPHONES_MAC="37:AF:41:BB:89:A3"   # WirelessH
SIGNAL=8                             # must match "signal" in the Waybar config

ICON_OFF="󰂲"
ICON_ON="󰂯"
ICON_CONNECTED="󰂱"

# ---------- helpers ----------

refresh() { pkill -RTMIN+"$SIGNAL" waybar 2>/dev/null; }

notify() {
    command -v notify-send >/dev/null && notify-send -a Bluetooth -i bluetooth "$1" "${2:-}"
}

json_escape() { sed 's/\\/\\\\/g; s/"/\\"/g'; }

powered()   { bluetoothctl show 2>/dev/null | grep -q "Powered: yes"; }
connected() { bluetoothctl info "$1" 2>/dev/null | grep -q "^[[:space:]]*Connected: yes"; }
name_of()   { bluetoothctl info "$1" 2>/dev/null | sed -n 's/^[[:space:]]*Alias: //p'; }
battery_of() {
    bluetoothctl info "$1" 2>/dev/null |
        sed -n 's/.*Battery Percentage:.*(\([0-9]*\)).*/\1/p'
}

# Point audio output at the headphones once their sink shows up
set_default_sink() {
    command -v pactl >/dev/null || return 0
    local id=${1//:/_} sink
    for _ in {1..20}; do
        sink=$(pactl list short sinks 2>/dev/null | awk -v m="$id" '$2 ~ m {print $2; exit}')
        if [[ -n $sink ]]; then
            pactl set-default-sink "$sink"
            return 0
        fi
        sleep 0.5
    done
    return 1
}

connect_device() {
    local mac=$1 name
    name=$(name_of "$mac"); name=${name:-$mac}

    powered || { bluetoothctl power on >/dev/null; sleep 1; }
    bluetoothctl trust "$mac" >/dev/null 2>&1
    timeout 15 bluetoothctl connect "$mac" >/dev/null 2>&1

    # bluetoothctl's exit code isn't always reliable, so check for real
    for _ in {1..10}; do
        connected "$mac" && break
        sleep 0.5
    done

    if connected "$mac"; then
        set_default_sink "$mac"
        notify "Connected" "$name"
    else
        notify "Couldn't connect" "$name — is the case open and phone Bluetooth off?"
    fi
    refresh
}

disconnect_device() {
    local mac=$1 name
    name=$(name_of "$mac"); name=${name:-$mac}
    bluetoothctl disconnect "$mac" >/dev/null 2>&1 && notify "Disconnected" "$name"
    refresh
}

toggle_device() {
    if connected "$1"; then disconnect_device "$1"; else connect_device "$1"; fi
}

# ---------- commands ----------

status() {
    local hint='Left: headphones · Right: menu · Middle: power'

    if ! powered; then
        printf '{"text":"%s","tooltip":"Bluetooth off\\n%s","class":"off"}\n' "$ICON_OFF" "$hint"
        return
    fi

    local macs mac name bat text="" tip="" first=1
    mapfile -t macs < <(bluetoothctl devices Connected 2>/dev/null | awk '{print $2}')

    if ((${#macs[@]} == 0)); then
        printf '{"text":"%s","tooltip":"Bluetooth on, nothing connected\\n%s","class":"on"}\n' "$ICON_ON" "$hint"
        return
    fi

    for mac in "${macs[@]}"; do
        name=$(name_of "$mac" | json_escape)
        bat=$(battery_of "$mac")
        if ((first)); then
            text="$ICON_CONNECTED $name${bat:+ $bat%}"
            first=0
        fi
        tip+="$name${bat:+ ($bat%)}\\n"
    done

    printf '{"text":"%s","tooltip":"%s%s","class":"connected"}\n' "$text" "$tip" "$hint"
}

power() {
    if powered; then
        bluetoothctl power off >/dev/null && notify "Bluetooth off"
    else
        bluetoothctl power on >/dev/null && notify "Bluetooth on"
    fi
    refresh
}

menu() {
    local -A by_label=()
    local lines=() mac name label choice

    if powered; then
        while read -r _ mac name; do
            [[ -z $mac ]] && continue
            if connected "$mac"; then
                label="$ICON_CONNECTED  Disconnect $name"
            else
                label="$ICON_ON  Connect $name"
            fi
            lines+=("$label")
            by_label[$label]=$mac
        done < <(bluetoothctl devices Paired 2>/dev/null)
        lines+=("$ICON_OFF  Turn Bluetooth off")
    else
        lines+=("$ICON_ON  Turn Bluetooth on")
    fi
    lines+=("󰐕  Pair a new device…" "  Open Blueman")

    choice=$(printf '%s\n' "${lines[@]}" | wofi --dmenu --prompt "Bluetooth" --cache-file /dev/null)
    [[ -z $choice ]] && return

    case $choice in
        *"Turn Bluetooth"*)     power ;;
        *"Pair a new device"*)  kitty -e bash -c 'echo "1. Put the device in pairing mode"; echo "2. Type: scan bredr   (or scan on)"; echo "3. When it appears: scan off, pair <MAC>, trust <MAC>, connect <MAC>, exit"; echo; bluetoothctl' ;;
        *"Open Blueman"*)       blueman-manager & ;;
        *)                      [[ -n ${by_label[$choice]} ]] && toggle_device "${by_label[$choice]}" ;;
    esac
}

case ${1:-status} in
    status) status ;;
    toggle) toggle_device "$HEADPHONES_MAC" ;;
    menu)   menu ;;
    power)  power ;;
    *)      echo "usage: $0 [status|toggle|menu|power]" >&2; exit 1 ;;
esac
