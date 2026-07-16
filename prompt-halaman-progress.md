# Prompt: Halaman Progress — GluCare

Gunakan prompt di bawah ini untuk AI design tool, AI coding assistant, atau brief ke tim desainer/developer.

---

## PROMPT

Saya sedang membangun halaman **Progress** untuk aplikasi kesehatan GluCare (AI Preventive Healthcare Platform, program pendampingan 90 hari untuk pencegahan prediabetes). Tolong bantu saya [rancang wireframe / buatkan prototype UI / buatkan kode komponen — sesuaikan kebutuhan] dengan struktur berikut.

### Konteks & Prinsip Utama
Halaman ini **fokus pada hasil dan evaluasi jangka panjang** — BUKAN tempat mengisi tracking harian (input harian ada di halaman terpisah bernama "Program"). Seluruh konten di halaman Progress bersifat **read-only**: tidak ada tombol untuk mengisi data apa pun di sini kecuali menekan tombol "Lihat Evaluasi" yang memicu pemanggilan API.

Halaman ini terdiri dari 3 tab: **Ringkasan**, **Grafik**, **Evaluasi AI**.

---

### Tab 1: Ringkasan

Snapshot cepat status pengguna:
```
Hari ke-45 dari 90

Level 7          1.850 XP
Streak 🔥        23 Hari (terpanjang)
Badge Terkumpul  5 dari 12

Risiko Terbaru
Health Score: 58 → 🟡 Sedang
(dibandingkan skor awal saat mulai program)
```

---

### Tab 2: Grafik

Visualisasi tren dari data historis, masing-masing dengan filter rentang waktu (7 hari / 30 hari / semua):

| Grafik | Sumber Data |
|---|---|
| Tren Risiko/Health Score | hasil analisis awal + evaluasi Hari 30/90 |
| Gula Darah | input glucose tracking (hari 7/14/30/60/90) |
| Jam Tidur | tracking harian |
| Menit Jalan Kaki | tracking harian |
| Skor Nutrisi (0-100) | tracking harian |
| Berat Badan (opsional) | update profil berkala |

Di bawah grafik yang relevan (terutama setelah Hari 30/90), tampilkan insight korelasi singkat jika data tersedia dari backend, contoh:
```
Korelasi Tidur-Gula Darah: Kuat
Semakin cukup tidur Anda, semakin stabil gula darah harian Anda.
```

---

### Tab 3: Evaluasi AI (bertahap sesuai progres hari)

**Sebelum Hari 30 — status terkunci:**
```
🔒 Evaluasi Bulan Pertama
Tersedia 12 hari lagi
[progress bar menuju hari ke-30]
```

**Saat Hari 30 tercapai — otomatis, tanpa input manual dari pengguna:**
```
Evaluasi Bulan Pertama

Kepatuhan Tidur        85%   🟢 Baik
Kepatuhan Jalan Kaki    72%   🟡 Cukup
Konsistensi Nutrisi     68%   🟡 Cukup
Streak Terpanjang       12 Hari

Perubahan Gula Darah
Rata-rata: 108 → 102 mg/dL   ↓ membaik
Tren: menurun stabil

Insight AI
[narasi 2-3 kalimat menyoroti pencapaian terbaik dan area yang 
perlu ditingkatkan bulan depan]

Rekomendasi Bulan Kedua
- [rekomendasi actionable singkat]
- [rekomendasi actionable singkat]

[ Lanjutkan Program ]
```

**Saat Hari 90 tercapai — evaluasi akhir dengan perbandingan awal vs akhir:**
```
Evaluasi Akhir Program (90 Hari)

Perbandingan Awal → Akhir
Health Score        63 → 41         ↓ 22 poin (membaik)
Gula Darah Rata²     112 → 96 mg/dL  ↓ membaik
Konsistensi Misi     -    → 82%

Insight Akhir
[narasi ringkas pencapaian keseluruhan 90 hari]

Rekomendasi Setelah Program
[saran menjaga kebiasaan jangka panjang + anjuran assessment ulang berkala]

[ Lihat Ringkasan Pencapaian ]
```
Tombol ini mengarah ke halaman terpisah "Program Selesai" (perayaan pencapaian + pilihan lanjut program baru atau assessment ulang) — bukan berhenti di tab ini.

---

### Ketentuan Desain
- Semua angka evaluasi (mean, tren, kepatuhan, korelasi) dihitung otomatis oleh backend dari akumulasi data tracking harian dan glucose tracking selama periode berjalan — jangan buat form input apa pun di tab Evaluasi AI.
- Gunakan kode warna konsisten: 🟢 baik/membaik, 🟡 cukup/perlu ditingkatkan, 🔴 kurang/memburuk.
- Insight AI ditulis dengan bahasa suportif dan memotivasi, bukan menghakimi — soroti pencapaian positif terlebih dahulu sebelum area yang perlu diperbaiki.
- Status "terkunci" sebelum Hari 30 sebaiknya tetap menampilkan progress visual (bukan sekadar ikon gembok kosong) agar terasa memotivasi, bukan membatasi.
- Grafik harus mendukung filter rentang waktu agar pengguna bisa melihat tren jangka pendek maupun keseluruhan 90 hari.
- Jangan sertakan elemen checklist, tombol "tandai selesai", atau input tracking apa pun di halaman ini — semua itu adalah tanggung jawab halaman "Program", bukan "Progress".

### Data Sumber (field API terkait)
```
Day30AssessmentInput: glucose_month1_mean, glucose_month1_std, 
  glucose_slope_month1, baseline_glucose, steps_month1_mean, 
  steps_consistency_m1, sleep_month1_mean, sleep_consistency_m1, 
  carbs_month1_mean, sleep_adherence_m1, steps_adherence_m1, 
  max_streak_m1, corr_sleep_glucose_m1, corr_steps_glucose_m1, 
  corr_carbs_glucose_m1

Day90AssessmentInput: month1_glucose_values, month3_glucose_values
```
Semua field ini dihitung otomatis oleh backend dari akumulasi DailyTrackingInput dan GlucoseTrackingInput — bukan input manual pengguna.

---

Sesuaikan kalimat pembuka prompt sesuai kebutuhan Anda — apakah untuk wireframe, prototype Figma/Claude visual, atau kode komponen (React Native/Flutter, dsb).
