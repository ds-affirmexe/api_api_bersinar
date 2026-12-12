#!/bin/bash
BASE=/opt/datapipeline
DEST=$BASE/backup
LOG=$BASE/logs/backup.log
STAMP=$(date '+%Y%m%d_%H%M%S')
FILE=$DEST/backup_$STAMP.tar.gz

echo "[$(date '+%F %T')] START backup" >> "$LOG"

if tar -czf "$FILE" -C "$BASE" data bin; then
    echo "[$(date '+%F %T')] SUCCESS backup -> $FILE" >> "$LOG"
else
    echo "[$(date '+%F %T')] FAILED backup" >> "$LOG"
fi

# hapus backup yang lebih dari 7 hari
find "$DEST" -name "backup_*.tar.gz" -mtime +7 -delete
