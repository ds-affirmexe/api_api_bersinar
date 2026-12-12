#!/bin/bash
BASE=/opt/datapipeline
LOG=$BASE/logs/pipeline.log
WEB=/var/www/html/portal/data

echo "[$(date '+%F %T')] START pipeline" >> "$LOG"

"$BASE/bin/pipeline.sh" >> "$LOG" 2>&1
STATUS=$?

if [ $STATUS -eq 0 ]; then
    echo "[$(date '+%F %T')] SUCCESS pipeline" >> "$LOG"
    # salin hasil ke portal web kalau foldernya sudah ada
    if [ -d "$WEB" ]; then
        cp "$BASE"/data/clean/* "$WEB"/ 2>> "$LOG"
    fi
else
    echo "[$(date '+%F %T')] FAILED pipeline (exit code $STATUS)" >> "$LOG"
fi
