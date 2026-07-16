# Prompt: Alur Aplikasi GluCare (AI Preventive Healthcare Platform)

Gunakan prompt di bawah ini untuk AI design tool, AI coding assistant (Claude Code, v0, Figma AI, dsb), atau sebagai brief ke tim developer/desainer.

---

## PROMPT

Saya sedang membangun aplikasi mobile bernama **GluCare** — sebuah AI Preventive Healthcare Platform untuk deteksi dini risiko prediabetes dan pendampingan gaya hidup sehat selama 90 hari. Tolong bantu saya [rancang wireframe / buatkan prototype / buatkan kode / dst — sesuaikan dengan kebutuhan] berdasarkan alur dan spesifikasi berikut.

### Tujuan Utama Aplikasi
1. Deteksi dini risiko prediabetes menggunakan AI (mode Clinical atau Kuesioner).
2. Mendampingi perubahan gaya hidup melalui Program 90 Hari dengan tracking harian dan gamifikasi.
3. Mengevaluasi perkembangan pengguna menggunakan AI pada Hari ke-30 dan Hari ke-90.

### Alur Aplikasi Lengkap (End-to-End)

```
Splash
   │
   ▼
Cek status pengguna
   │
   ├── Belum pernah analisis ──▶ Onboarding ▶ Login/Register ▶ Lengkapi Profil
   │                                                                  │
   └── Sudah punya program aktif ──▶ Home                            ▼
                                       ▲                        Analisis AI
                                       │                              │
                                       │                              ▼
                                       │                        Hasil Analisis
                                       │                              │
                                       │                              ▼
                                       │                        Setup Program
                                       │                              │
                                       └──────────────────────────────┘
                                                     │
                                                     ▼
                                        Home ⇄ Program (Tracking Harian)
                                                     │
                                                     ▼
                                             Progress (Grafik/Ringkasan)
                                                     │
                                                     ▼
                                          Evaluasi AI Hari 30 (otomatis)
                                                     │
                                                     ▼
                                              Lanjut Program
                                                     │
                                                     ▼
                                          Evaluasi AI Hari 90 (otomatis)
                                                     │
                                                     ▼
                                    Program Selesai (ringkasan pencapaian)
                                                     │
                                                     ▼
                                              Assessment Ulang
```

### Detail Setiap Layar

**1. Splash**
Cek token login dan status program aktif. Jika belum login → Onboarding. Jika sudah login dan punya program aktif → langsung Home (skip semua langkah analisis ulang).

**2. Onboarding** (3 halaman)
- Halaman 1: AI Risk Detection — deteksi risiko prediabetes menggunakan AI.
- Halaman 2: 90-Day Healthy Program — pendampingan gaya hidup 90 hari.
- Halaman 3: Monitor Your Progress — evaluasi AI dan gamifikasi.

**3. Login / Register**

**4. Lengkapi Profil**
Input: Nama, Umur, Jenis Kelamin, Tinggi Badan, Berat Badan. Sistem menghitung BMI otomatis.

**5. Analisis AI**
Pengguna memilih salah satu mode:

- **Mode Clinical** — form input:
  - Gula Darah Puasa, Umur, Lingkar Pinggang, BMI, HDL, Trigliserida, Tekanan Darah Sistolik, Tekanan Darah Diastolik, Jenis Kelamin.
  - `map_pressure` dan `tg_hdl_ratio` **dihitung otomatis di frontend** dari field di atas — JANGAN ditanyakan ke pengguna sebagai input terpisah.
  - Jika pengguna tidak punya data lab, sediakan tombol "Gunakan Kuesioner saja" agar tidak dead-end.

- **Mode Kuesioner** — semua input berupa **pilihan kategori (chip/radio)**, bukan angka bebas:
  - Kelompok Umur, Jenis Kelamin, Kategori BMI, Kategori Lingkar Pinggang, Hipertensi (Ya/Tidak), Riwayat Obesitas Keluarga (Ya/Tidak).
  - App memetakan pilihan ke kode integer sebelum dikirim ke API.

**6. Hasil Analisis**
Tampilkan: Health Score (skor angka), Risk Level (Rendah/Sedang/Tinggi dengan warna hijau/kuning/merah), Faktor Risiko (list singkat), Insight AI (penjelasan singkat penyebab risiko). CTA: "Mulai Program 90 Hari". Halaman ini TIDAK memberi target program otomatis — target diisi manual di langkah berikutnya.

**7. Setup Program**
Pengguna mengisi target secara MANUAL (sesuai kontrak `EnrollInput`):
- Target Tidur (jam) → `sleep_target_hours`
- Target Jalan Kaki (menit) → `walking_target_minutes`
- Tujuan Nutrisi → `nutrition_goal`, berupa pilihan preset teks (misal "Rendah Karbohidrat" / "Seimbang" / "Tinggi Serat"), BUKAN input angka porsi.
- Tidak ada target "Air Putih" — field ini tidak ada di backend, jangan ditampilkan.
CTA: "Mulai Program".

**8. Home** (ringkasan read-only, bukan tempat input)
- Sapaan personal ("Halo, [Nama] 👋")
- Health Score Card (skor terkini + link "Lihat Detail Analisis")
- Level & XP, Streak (🔥 jumlah hari berturut-turut)
- Program Card (Hari ke-berapa, progress bar %, CTA "Lanjut Program")
- Checklist Hari Ini (read-only status, tap → diarahkan ke tab Program untuk isi, bukan bisa diisi langsung dari Home)
- AI Tips (tip harian singkat)

**9. Program** (halaman paling sering dibuka — fokus aksi harian, BUKAN grafik/riwayat)
- Hero Card: Program 90 Hari, Hari ke-X, progress bar %, Level/XP/Streak.
- Motivasi Hari Ini (teks singkat, berubah tiap hari).
- Misi Hari Ini (checklist otomatis tercentang berdasarkan tracking):
  - ☐ Tidur — dari `sleep_hours`
  - ☐ Jalan Kaki — dari `walking_minutes`
  - ☐ Nutrisi — dari `nutrition_score` (dihitung dari mini-kuesioner nutrisi harian, skala 0–100, BUKAN diisi pengguna sebagai angka langsung)
- Daily Tracking (input manual): Jam Tidur, Menit Jalan, mini-kuesioner nutrisi (yang lalu dihitung jadi `nutrition_score`).
- Progress Hari Ini (mis. "75% — 3/4 misi selesai").
- Challenge Mingguan (target ekstra, misal "Jalan Kaki 200 Menit", dengan reward XP).
- Reminder Gula Darah — HANYA muncul pada Hari 7, 14, 30, 60, 90. Input: satu angka `glucose_value` (sesuai `GlucoseTrackingInput`).
- AI Insight Harian (feedback singkat berdasarkan tracking hari ini).
- Reward saat semua misi selesai: animasi + XP + Streak bertambah (tampilkan sebagai modal/animasi, bukan cuma card statis di scroll bawah).

**10. Progress** (fokus hasil dan evaluasi, TIDAK ada aksi/tracking harian di sini)
- Tab Ringkasan: Hari ke-, XP, Level, Badge, Streak, Risiko terbaru.
- Tab Grafik: visualisasi Risiko, Gula Darah, Berat Badan, Tidur, Jalan, Nutrisi dari waktu ke waktu.
- Tab Evaluasi AI:
  - Sebelum Hari 30: tampilkan status terkunci dengan hitung mundur ("12 hari lagi").
  - Hari 30 & Hari 90: evaluasi **sepenuhnya otomatis** — backend menghitung statistik agregat (mean, std, slope, consistency, correlation) dari akumulasi Daily Tracking + Glucose Tracking selama periode berjalan, lalu mengirimkannya ke AI. Pengguna TIDAK mengisi form apa pun di sini, cukup tombol "Lihat Evaluasi".
  - Hari 90: tambahkan perbandingan Awal vs Akhir Program (penurunan risiko, perubahan gula darah, konsistensi, insight akhir, rekomendasi).

**11. Program Selesai (setelah Hari 90)**
Halaman ringkasan pencapaian/perayaan sebagai jeda emosional sebelum lanjut — bukan langsung redirect:
- Perbandingan Awal vs Akhir Program
- Total XP, Badge yang didapat, Streak terpanjang
- Insight akhir + rekomendasi
- Dua pilihan CTA: "Mulai Program 90 Hari Berikutnya" atau "Assessment Ulang"

**12. Profil**
- Informasi (Foto, Nama, Email)
- Data Kesehatan (Tinggi, Berat, BMI)
- Riwayat Analisis (arsip lengkap semua analisis yang pernah dilakukan — berbeda dari tab Analisis di navbar yang hanya menampilkan status terkini)
- Riwayat Evaluasi AI
- Achievement (Badge, XP, Level)
- Pengaturan (Notifikasi, Bantuan, Tentang, Logout)

### Navigasi (Bottom Navbar — 5 tab)

```
🏠 Home        → ringkasan read-only
🔍 Analisis    → health score terkini + tren mini-grafik + CTA cek ulang risiko
                 (badge notifikasi muncul saat mendekati Hari 30/60/90)
🎯 Program     → (EMPHASIZED: posisi tengah, ikon lebih besar dengan latar lingkar)
                 tracking harian, misi, gamifikasi
                 (badge notifikasi muncul jika misi hari ini belum selesai)
📈 Progres     → grafik + evaluasi AI
                 (badge notifikasi muncul saat evaluasi Hari 30/90 siap dilihat)
👤 Profil      → data diri, riwayat lengkap, pengaturan
```

Ketentuan navbar:
- Setiap tab menggunakan ikon + label teks (bukan ikon saja), agar ramah untuk semua kalangan usia pengguna.
- Tab aktif: warna solid brand (biru/hijau) + label bold. Tab nonaktif: abu-abu/outline.
- Tab Program dibuat menonjol secara visual karena merupakan halaman yang paling sering dibuka setiap hari.
- Tab Analisis (navbar) menampilkan status TERKINI saja; riwayat lengkap analisis tetap berada di Profil agar tidak duplikasi.

### Sistem Gamifikasi
- **XP** didapat dari: login harian, menyelesaikan misi, mengisi tracking, challenge mingguan, evaluasi AI selesai.
- **Level** meningkat berdasarkan akumulasi XP.
- **Badge** contoh: First Assessment, Hydration Hero, Walking Champion, Sleep Master, 7-Day Streak, 30-Day Champion, 90-Day Finisher.
- **Streak** bertambah jika pengguna menyelesaikan misi harian secara konsisten setiap hari.
- **Challenge Mingguan** sebagai target tambahan di luar misi harian untuk menjaga variasi motivasi.

### Kontrak Data API (patuhi persis field ini, jangan menambah/mengurangi)
```
ClinicalInput: glucose_fasting, age, waist_cm, bmi, hdl, triglycerides,
               bp_systolic, bp_diastolic, gender, map_pressure, tg_hdl_ratio
               (map_pressure & tg_hdl_ratio dihitung otomatis di frontend)

QuestionnaireInput: age_band, gender, bmi_category, waist_category,
                     hypertension, overweight_history
                     (semua berupa kode integer dari pilihan kategori)

EnrollInput: user_id, sleep_target_hours, walking_target_minutes, nutrition_goal
             (diisi manual oleh pengguna di Setup Program)

DailyTrackingInput: user_id, day (1-90), sleep_hours, walking_minutes,
                     nutrition_score (0-100)
                     (tidak ada field air minum)

GlucoseTrackingInput: user_id, day (1-90), glucose_value
                       (input terpisah, hanya di hari 7/14/30/60/90)

Day30AssessmentInput / Day90AssessmentInput: dihitung otomatis oleh backend
             dari akumulasi tracking (mean, std, slope, consistency, correlation)
             — TIDAK ada input manual dari pengguna di titik ini
```

### Prinsip Desain yang Harus Dipegang
1. Home = ringkasan pasif (read-only). Program = satu-satunya tempat input tracking harian. Jangan duplikasi fungsi input di dua tempat.
2. Progress = fokus hasil/grafik/evaluasi. Jangan taruh aksi tracking harian atau checklist yang bisa diisi di halaman ini.
3. Setiap alur harus punya jalan keluar (tidak ada dead-end) — misal opsi pindah dari Clinical ke Kuesioner jika data lab tidak tersedia.
4. Reward besar (semua misi selesai, program selesai 90 hari) ditampilkan sebagai momen animasi/modal, bukan sekadar card statis di scroll bawah.
5. Reminder Gula Darah dan evaluasi AI harus benar-benar saling terhubung datanya — bukan fitur terpisah yang berdiri sendiri.

---

Sesuaikan bagian pembuka prompt (kalimat "tolong bantu saya...") sesuai kebutuhan Anda — apakah untuk membuat wireframe, prototype Figma, atau langsung kode aplikasi (React Native/Flutter, dsb).
