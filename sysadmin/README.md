# Bagian SysAdmin

## Isi
- `bin/run_pipeline.sh` : pembungkus pipeline, mencatat log eksekusi ke `logs/pipeline.log`
- `bin/backup.sh`       : backup `data` dan `bin` ke `backup/` (simpan 7 hari)
- `crontab.txt`         : jadwal cron yang dipakai
- `apache/portal.conf`  : konfigurasi Apache untuk alamat `/portal`

## Setup singkat
1. Salin skrip ke `/opt/datapipeline/bin/` lalu `chmod +x`.
2. Pasang jadwal: `crontab sysadmin/crontab.txt`
3. Instal Apache: `sudo apt install apache2`
4. Aktifkan konfigurasi: `sudo a2enconf portal && sudo systemctl reload apache2`
5. Portal dibuka di `http://IP-SERVER/portal/`

## Hak akses
Grup `datateam` memiliki akses ke `/opt/datapipeline`; folder web dimiliki `www-data:datateam`.
