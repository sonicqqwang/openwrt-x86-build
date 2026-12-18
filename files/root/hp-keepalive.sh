#!/bin/sh

IP="192.168.10.112"
LOG="/tmp/hp-keepalive.log"
OLD_LOG="/tmp/hp-keepalive.log.1"
MAX_SIZE=5242880

echo "$(date '+%Y-%m-%d %H:%M:%S') START" >> "$LOG"

while true; do
    NOW=$(date '+%Y-%m-%d %H:%M:%S')
    RESULT=$(ping -c 1 -W 2 "$IP" 2>&1)

    if echo "$RESULT" | grep -q "bytes from"; then
        LATENCY=$(echo "$RESULT" |
            sed -n 's/.*time=\([0-9.]*\).*/\1/p')
        echo "$NOW OK ${LATENCY:-unknown}ms" >> "$LOG"
    else
        echo "$NOW FAIL" >> "$LOG"
    fi

    SIZE=$(wc -c < "$LOG")

    if [ "$SIZE" -ge "$MAX_SIZE" ]; then
        mv -f "$LOG" "$OLD_LOG"
        echo "$(date '+%Y-%m-%d %H:%M:%S') LOG_ROTATED" > "$LOG"
    fi

    sleep 2
done
