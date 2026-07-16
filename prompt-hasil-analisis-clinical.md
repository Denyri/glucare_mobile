# Prompt: Halaman Hasil Analisis (Mode Clinical) — GluCare

Gunakan prompt di bawah ini untuk AI design tool, AI coding assistant, atau brief ke tim desainer/developer.

---

## PROMPT

Saya sedang membangun halaman **Hasil Analisis** untuk aplikasi kesehatan GluCare, khusus untuk pengguna yang memilih mode **Clinical Assessment** (input berbasis data lab). Tolong bantu saya [rancang wireframe / buatkan prototype UI / buatkan kode komponen — sesuaikan kebutuhan] dengan struktur berikut.

### Konteks
Halaman ini muncul setelah pengguna mengisi form Clinical Assessment (Gula Darah Puasa, Umur, Lingkar Pinggang, BMI, HDL, Trigliserida, Tekanan Darah Sistolik, Tekanan Darah Diastolik, Jenis Kelamin) dan data tersebut sudah diproses oleh AI. Halaman ini juga menjadi jembatan sebelum pengguna lanjut ke "Setup Program 90 Hari".

### Struktur Konten (urut dari atas ke bawah)

**1. Health Score & Risk Level**
- Angka skor besar (0-100), contoh: `63`
- Label level risiko dengan warna: 🟢 Rendah / 🟡 Sedang / 🔴 Tinggi

**2. Breakdown Faktor Risiko (per indikator klinis)**
Tampilkan setiap indikator sebagai baris terpisah, masing-masing dengan: nama indikator, status warna (🟢/🟡/🔴), dan nilai aktualnya:
```
Gula Darah Puasa       🔴 Tinggi              112 mg/dL
HDL                    🟢 Normal              55 mg/dL
Trigliserida           🟡 Perlu Diperhatikan  165 mg/dL
Rasio TG/HDL           🟡 Sedang              3.0
Tekanan Darah          🟢 Normal              118/78 mmHg
Tekanan Arteri Rata²   🟢 Normal              91 mmHg
BMI                    🟡 Overweight          26.4
Lingkar Pinggang       🔴 Berisiko            98 cm
```
Catatan teknis: nilai "Rasio TG/HDL" dan "Tekanan Arteri Rata²" (map_pressure & tg_hdl_ratio) dihitung otomatis di frontend dari field lain — bukan input terpisah dari pengguna — namun tetap ditampilkan di sini sebagai insight klinis yang bermakna.

**3. Insight AI**
Narasi singkat (2-4 kalimat) yang menyoroti 2-3 faktor paling berpengaruh saja terhadap skor risiko — jangan membahas seluruh 8 indikator sekaligus agar tidak membuat pengguna kewalahan. Contoh nada tulisan:
> "Risiko Anda terutama dipengaruhi oleh kadar gula darah puasa yang sudah di atas normal, dikombinasikan dengan lingkar pinggang yang menunjukkan penumpukan lemak visceral. HDL Anda masih dalam batas baik, yang menjadi faktor pelindung."

**4. Rekomendasi Awal**
Satu paragraf singkat yang menghubungkan hasil analisis dengan arah Program 90 Hari yang akan dijalani. Contoh:
> "Berdasarkan hasil ini, program 90 hari akan difokuskan pada peningkatan aktivitas fisik dan perbaikan pola makan untuk menurunkan gula darah dan lingkar pinggang secara bertahap."

**5. Call to Action**
Tombol utama: `Mulai Program 90 Hari` → mengarah ke halaman Setup Program (EnrollInput).

### Ketentuan Desain
- Gunakan kode warna konsisten di seluruh halaman: 🟢 hijau = normal, 🟡 kuning = perlu diperhatikan/borderline, 🔴 merah = berisiko tinggi.
- Breakdown faktor risiko harus scannable — gunakan layout baris/list, bukan paragraf, agar pengguna bisa cepat menangkap indikator mana yang bermasalah.
- Insight AI dan Rekomendasi ditulis dengan bahasa awam (non-medis), empatik, dan tidak menghakimi — hindari istilah yang menakut-nakuti.
- Halaman ini adalah versi "kaya data" dibanding hasil dari mode Kuesioner. Mode Kuesioner tidak menampilkan breakdown angka lab (karena tidak ada data tersebut), cukup Health Score + Risk Level + Insight umum berbasis kategori.
- Pastikan seluruh angka yang ditampilkan berasal dari hasil pemrosesan AI/backend — jangan menampilkan estimasi atau placeholder di UI produksi.

### Data Sumber (field ClinicalInput)
```
glucose_fasting, age, waist_cm, bmi, hdl, triglycerides,
bp_systolic, bp_diastolic, gender, map_pressure, tg_hdl_ratio
```
(map_pressure dan tg_hdl_ratio dihitung otomatis di frontend sebelum dikirim ke API, bukan input manual pengguna)

---

Sesuaikan kalimat pembuka prompt sesuai kebutuhan Anda — apakah untuk wireframe, prototype Figma/Claude visual, atau kode komponen (React Native/Flutter, dsb).
