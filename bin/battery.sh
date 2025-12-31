#!/bin/bash

# Battery Details Checker - Direct sysfs access
# Minimal, clean output

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
GRAY='\033[0;90m'
NC='\033[0m'

# Find battery path
BAT_PATH=""
for bat in /sys/class/power_supply/BAT*; do
    if [ -d "$bat" ]; then
        BAT_PATH="$bat"
        break
    fi
done

if [ -z "$BAT_PATH" ]; then
    echo "Error: No battery found"
    exit 1
fi

# Helper function to read sysfs files
read_value() {
    if [ -f "$1" ]; then
        cat "$1" 2>/dev/null || echo "N/A"
    else
        echo "N/A"
    fi
}

# Read battery values
STATUS=$(read_value "$BAT_PATH/status")
CAPACITY=$(read_value "$BAT_PATH/capacity")
CYCLE_COUNT=$(read_value "$BAT_PATH/cycle_count")
MANUFACTURER=$(read_value "$BAT_PATH/manufacturer")
MODEL=$(read_value "$BAT_PATH/model_name")
TECHNOLOGY=$(read_value "$BAT_PATH/technology")

# Energy values (in µWh)
ENERGY_NOW=$(read_value "$BAT_PATH/energy_now")
ENERGY_FULL=$(read_value "$BAT_PATH/energy_full")
ENERGY_DESIGN=$(read_value "$BAT_PATH/energy_full_design")
POWER_NOW=$(read_value "$BAT_PATH/power_now")

# Voltage (in µV)
VOLTAGE_NOW=$(read_value "$BAT_PATH/voltage_now")

# Fallback to charge values if energy not available
if [ "$ENERGY_NOW" = "N/A" ]; then
    CHARGE_NOW=$(read_value "$BAT_PATH/charge_now")
    CHARGE_FULL=$(read_value "$BAT_PATH/charge_full")
    CHARGE_DESIGN=$(read_value "$BAT_PATH/charge_full_design")
    CURRENT_NOW=$(read_value "$BAT_PATH/current_now")

    if [ "$VOLTAGE_NOW" != "N/A" ] && [ "$CHARGE_NOW" != "N/A" ]; then
        ENERGY_NOW=$(awk "BEGIN {printf \"%.0f\", $CHARGE_NOW * $VOLTAGE_NOW / 1000000}")
        ENERGY_FULL=$(awk "BEGIN {printf \"%.0f\", $CHARGE_FULL * $VOLTAGE_NOW / 1000000}")
        ENERGY_DESIGN=$(awk "BEGIN {printf \"%.0f\", $CHARGE_DESIGN * $VOLTAGE_NOW / 1000000}")
        POWER_NOW=$(awk "BEGIN {printf \"%.0f\", $CURRENT_NOW * $VOLTAGE_NOW / 1000000}")
    fi
fi

# Convert units
to_wh() {
    if [ "$1" != "N/A" ] && [ "$1" -gt 0 ] 2>/dev/null; then
        awk "BEGIN {printf \"%.2f\", $1 / 1000000}"
    else
        echo "N/A"
    fi
}

to_watts() {
    if [ "$1" != "N/A" ] && [ "$1" -gt 0 ] 2>/dev/null; then
        awk "BEGIN {printf \"%.2f\", $1 / 1000000}"
    else
        echo "N/A"
    fi
}

to_volts() {
    if [ "$1" != "N/A" ] && [ "$1" -gt 0 ] 2>/dev/null; then
        awk "BEGIN {printf \"%.2f\", $1 / 1000000}"
    else
        echo "N/A"
    fi
}

# Calculate battery health
HEALTH="N/A"
if [ "$ENERGY_FULL" != "N/A" ] && [ "$ENERGY_DESIGN" != "N/A" ]; then
    HEALTH=$(awk "BEGIN {printf \"%.1f\", ($ENERGY_FULL / $ENERGY_DESIGN) * 100}")
fi

# Calculate time remaining
TIME_REMAINING="N/A"
if [ "$POWER_NOW" != "N/A" ] && [ "$POWER_NOW" -gt 0 ] 2>/dev/null; then
    if [ "$STATUS" = "Discharging" ] && [ "$ENERGY_NOW" != "N/A" ]; then
        MINUTES=$(awk "BEGIN {printf \"%.0f\", ($ENERGY_NOW / $POWER_NOW) * 60}")
        HOURS=$((MINUTES / 60))
        MINS=$((MINUTES % 60))
        TIME_REMAINING="${HOURS}h ${MINS}m"
    elif [ "$STATUS" = "Charging" ] && [ "$ENERGY_FULL" != "N/A" ] && [ "$ENERGY_NOW" != "N/A" ]; then
        REMAINING_ENERGY=$((ENERGY_FULL - ENERGY_NOW))
        MINUTES=$(awk "BEGIN {printf \"%.0f\", ($REMAINING_ENERGY / $POWER_NOW) * 60}")
        HOURS=$((MINUTES / 60))
        MINS=$((MINUTES % 60))
        TIME_REMAINING="${HOURS}h ${MINS}m"
    fi
fi

# Set colors based on values
if [ "$CAPACITY" != "N/A" ]; then
    if [ "$CAPACITY" -ge 80 ]; then
        BAT_COLOR=$GREEN
    elif [ "$CAPACITY" -ge 20 ]; then
        BAT_COLOR=$YELLOW
    else
        BAT_COLOR=$RED
    fi
fi

if [ "$HEALTH" != "N/A" ]; then
    HEALTH_VAL=$(echo "$HEALTH" | cut -d. -f1)
    if [ "$HEALTH_VAL" -ge 80 ]; then
        HEALTH_COLOR=$GREEN
    elif [ "$HEALTH_VAL" -ge 60 ]; then
        HEALTH_COLOR=$YELLOW
    else
        HEALTH_COLOR=$RED
    fi
fi

# Calculate wear
WEAR="N/A"
if [ "$ENERGY_FULL" != "N/A" ] && [ "$ENERGY_DESIGN" != "N/A" ]; then
    WEAR=$(awk "BEGIN {printf \"%.1f\", (1 - $ENERGY_FULL/$ENERGY_DESIGN) * 100}")
fi

# Output
echo ""
echo "BATTERY STATUS"
echo ""
echo -e "  Charge Level      ${BAT_COLOR}${CAPACITY}%${NC}"
echo -e "  Status            $STATUS"

if [ "$TIME_REMAINING" != "N/A" ]; then
    if [ "$STATUS" = "Charging" ]; then
        echo -e "  Time to Full      $TIME_REMAINING"
    else
        echo -e "  Time Remaining    $TIME_REMAINING"
    fi
fi

WATTS=$(to_watts "$POWER_NOW")
if [ "$WATTS" != "N/A" ]; then
    if [ "$STATUS" = "Charging" ]; then
        echo -e "  Charging Rate     $WATTS W"
    else
        echo -e "  Power Draw        $WATTS W"
    fi
fi

echo ""
echo "BATTERY HEALTH"
echo ""
[ "$HEALTH" != "N/A" ] && echo -e "  Health            ${HEALTH_COLOR}${HEALTH}%${NC}"
[ "$WEAR" != "N/A" ] && echo -e "  Wear Level        $WEAR%"

ENERGY_FULL_WH=$(to_wh "$ENERGY_FULL")
ENERGY_DESIGN_WH=$(to_wh "$ENERGY_DESIGN")
[ "$ENERGY_FULL_WH" != "N/A" ] && echo -e "  Current Capacity  $ENERGY_FULL_WH Wh"
[ "$ENERGY_DESIGN_WH" != "N/A" ] && echo -e "  Design Capacity   $ENERGY_DESIGN_WH Wh"
[ "$CYCLE_COUNT" != "N/A" ] && [ "$CYCLE_COUNT" != "0" ] && echo -e "  Charge Cycles     $CYCLE_COUNT"

echo ""
echo "BATTERY INFO"
echo ""
[ "$MANUFACTURER" != "N/A" ] && echo -e "  Manufacturer      $MANUFACTURER"
[ "$MODEL" != "N/A" ] && echo -e "  Model             $MODEL"
[ "$TECHNOLOGY" != "N/A" ] && echo -e "  Technology        $TECHNOLOGY"

VOLTAGE=$(to_volts "$VOLTAGE_NOW")
[ "$VOLTAGE" != "N/A" ] && echo -e "  Voltage           $VOLTAGE V"

echo ""
