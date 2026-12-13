# API_API_BERSINAR — Air Quality Data Pipeline & Service

Repositori ini merupakan *miniproject* mata kuliah **Workshop Sistem Operasi dan Jaringan** yang mengintegrasikan pengambilan data kualitas udara secara *real-time* dan *hourly* dari **Open-Meteo Air Quality API** ke dalam alur pemrosesan data dan layanan yang berjalan di lingkungan sistem operasi serta jaringan yang terkelola.

---

## Informasi Akademik & Tim

* **Mata Kuliah:** Workshop Sistem Operasi dan Jaringan
* **Dosen Pengampu:** Yesta Medya Mahardhika, S.Tr.Kom., M.T.
* **Repositori:** [https://github.com/ds-affirmexe/api_api_bersinar](https://github.com/ds-affirmexe/api_api_bersinar)

### Pembagian Peran Anggota Kelompok

| Nama | NRP / NIM | Peran | Tanggung Jawab Utama |
| :--- | :--- | :--- | :--- |
| **Mazizah Ubaidatur Roziqoh** | `3326600062` | **Data Engineer** | Ekstraksi data dari Open-Meteo API, validasi skema, transformasi, dan penyimpanan data *hourly* serta *current*. |
| **Aqeela Fazle Mawla Ramadhan** | `3326600067` | **DevOps Engineer** | Otomatisasi *build*/deployment, manajemen konfigurasi lingkungan (`.env`), CI/CD, dan orkestrasi layanan/kontainer. |
| **Ghulam Zaki Putra Alum** | `3326600083` | **System Administrator** | Administrasi OS server/VM, konfigurasi jaringan & *firewall*, manajemen pengguna/hak akses, serta *monitoring* layanan. |

---

## Sumber Data & Endpoint API

Proyek ini mengonsumsi **Open-Meteo Air Quality API** tanpa kunci API (*API key*):

```http
GET [https://air-quality-api.open-meteo.com/v1/air-quality?latitude=52.52&longitude=13.41&hourly=pm10,pm2_5,carbon_monoxide,nitrogen_dioxide,ozone&current=ozone,carbon_monoxide](https://air-quality-api.open-meteo.com/v1/air-quality?latitude=52.52&longitude=13.41&hourly=pm10,pm2_5,carbon_monoxide,nitrogen_dioxide,ozone&current=ozone,carbon_monoxide)
