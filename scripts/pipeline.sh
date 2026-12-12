#!/bin/bash
set -e

TODAY=$(date +%F)
BASE="/mini_project"
RAW="$BASE/data/raw/$TODAY"
CLEAN="$BASE/data/clean/$TODAY"
LATEST="$BASE/data/latest"
LOG="$BASE/logs/pipeline.log"

mkdir -p "$RAW" "$CLEAN" "$LATEST" "$BASE/logs"

VARS="pm10,pm2_5,carbon_monoxide,nitrogen_dioxide,ozone"
URL="https://air-quality-api.open-meteo.com/v1/air-quality?latitude=-6.2088&longitude=106.8456&hourly=$VARS&timezone=Asia%2FJakarta&format=csv"

echo "[$(date)] Mulai pipeline..." | tee -a "$LOG"

# 1. Cek konektivitas jaringan ke API
if curl -4 -fsI "$URL" > /dev/null; then
    echo "[$(date)] Koneksi API OK" | tee -a "$LOG"
else
    echo "[$(date)] ERROR: Koneksi API gagal" | tee -a "$LOG"
    exit 1
fi

# 2. Ingestion: Ambil data API publik & log Apache
curl -4 -s "$URL" -o "$RAW/air_quality_raw.csv"

if [ -r /var/log/apache2/access.log ]; then
    cp /var/log/apache2/access.log "$RAW/apache_raw.log"
    LOG_SRC="/var/log/apache2/access.log"
else
    cp "$BASE/sample/access.log" "$RAW/apache_raw.log"
    LOG_SRC="$BASE/sample/access.log (fallback)"
fi

# 3. Cleaning CSV Open-Meteo (hapus \r, metadata, satuan, baris kosong & NaN)
tr -d '\r' < "$RAW/air_quality_raw.csv" \
    | tail -n +4 \
    | sed '1s/ ([^)]*)//g' \
    | grep -v '^$' \
    | grep -v 'NaN' \
    > "$CLEAN/air_quality_clean.csv"

# 4. Cleaning Log Apache ke CSV
echo "ip,waktu,method,endpoint,status,bytes" > "$CLEAN/apache_clean.csv"
awk '{gsub(/^\[/,"",$4); gsub(/^"/,"",$6); print $1","$4","$6","$7","$9","$10}' "$RAW/apache_raw.log" >> "$CLEAN/apache_clean.csv"

# 5. Ringkasan Statistik
TOTAL=$(tail -n +2 "$CLEAN/air_quality_clean.csv" | wc -l)
PM25_MIN=$(tail -n +2 "$CLEAN/air_quality_clean.csv" | cut -d',' -f3 | sort -n | head -n 1)
PM25_MAX=$(tail -n +2 "$CLEAN/air_quality_clean.csv" | cut -d',' -f3 | sort -n | tail -n 1)
PM25_AVG=$(awk -F',' 'NR>1 {s+=$3; n++} END {printf "%.2f", s/n}' "$CLEAN/air_quality_clean.csv")

REQ_TOTAL=$(tail -n +2 "$CLEAN/apache_clean.csv" | wc -l)
REQ_200=$(awk -F',' 'NR>1 && $5==200 {c++} END {print c+0}' "$CLEAN/apache_clean.csv")
REQ_404=$(awk -F',' 'NR>1 && $5==404 {c++} END {print c+0}' "$CLEAN/apache_clean.csv")

cat << SUMMARY > "$CLEAN/summary.txt"
=== RINGKASAN STATISTIK ($TODAY) ===
Sumber Log     : $LOG_SRC

[Kualitas Udara - Jakarta]
Total Data Jam : $TOTAL
PM2.5 Rata-rata: $PM25_AVG ug/m3
PM2.5 Minimum  : $PM25_MIN ug/m3
PM2.5 Maksimum : $PM25_MAX ug/m3

[Log Web Server Apache]
Total Request  : $REQ_TOTAL
Status 200 OK  : $REQ_200
Status 404     : $REQ_404
SUMMARY

# 6. Salin hasil terbaru ke data/latest/ untuk portal Apache
cp "$CLEAN/air_quality_clean.csv" "$CLEAN/apache_clean.csv" "$CLEAN/summary.txt" "$LATEST/"

echo "[$(date)] Pipeline selesai!" | tee -a "$LOG"
