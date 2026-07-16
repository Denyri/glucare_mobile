# Prompt: Bangun Streak API dengan Fitur Streak Freeze (ala Duolingo)

Gunakan prompt di bawah ini untuk diberikan ke AI coding assistant (Claude Code, Cursor, dll).

---

## PROMPT

Buatkan saya sebuah REST API untuk sistem **streak** (seperti streak harian Duolingo), dengan spesifikasi berikut:

### Stack
- Database: [ISI: PostgreSQL / MySQL / SQLite]


### Skema Database

**Tabel `user_streaks`**
- `user_id` (PK)
- `current_streak` (int, default 0)
- `longest_streak` (int, default 0)
- `last_activity_date` (date, nullable)
- `freeze_count` (int, default 0) — jumlah freeze yang dimiliki user
- `freeze_used_dates` (array/json, nullable) — tanggal-tanggal saat freeze dipakai
- `timezone` (string, default 'UTC')
- `updated_at` (timestamp)

**Tabel `activity_logs`** (opsional, untuk histori/kalender)
- `id` (PK)
- `user_id` (FK)
- `activity_date` (date)
- `type` (enum: `checkin`, `freeze_used`)
- `created_at` (timestamp)

### Logika Utama — Endpoint Checkin (`POST /streak/checkin`)

Hitung selisih hari antara `today` (dalam timezone user) dan `last_activity_date`, lalu jalankan logika berikut:

1. **Selisih = 0** → user sudah checkin hari ini. Return status `already_checked_in`, tidak ada perubahan.
2. **Selisih = 1** → lanjutan normal. `current_streak += 1`. Update `longest_streak` jika perlu.
3. **Selisih = 2** (tepat 1 hari terlewat) → **cek apakah user punya freeze**:
   - Jika `freeze_count > 0`: pakai 1 freeze otomatis untuk menutup hari yang terlewat, `freeze_count -= 1`, catat di `freeze_used_dates`, lalu `current_streak += 1` (streak TETAP lanjut, seolah tidak pernah putus). Return status `streak_saved_by_freeze`.
   - Jika `freeze_count == 0`: streak putus, `current_streak = 1`. Return status `streak_broken`.
4. **Selisih > 2** (lebih dari 1 hari terlewat) → freeze tidak bisa menutup lebih dari 1 hari kosong sekaligus. Streak putus, `current_streak = 1`, meskipun user punya freeze tersisa (freeze tidak dikonsumsi). Return status `streak_broken`.
5. **`last_activity_date` null** (user baru) → `current_streak = 1`.

Update `last_activity_date = today` di semua kasus kecuali kasus 1. Simpan perubahan dalam **satu transaction** untuk mencegah race condition (gunakan row lock / `SELECT ... FOR UPDATE` jika database mendukung).

### Endpoint Freeze

- `POST /streak/freeze/earn` — tambah `freeze_count` (misal dipicu setelah user mencapai kelipatan 7 hari streak, atau dari sistem reward/poin — buat konfigurasi yang fleksibel).
- `POST /streak/freeze/use` — opsional, untuk pemakaian freeze manual (bukan otomatis) jika user ingin sengaja skip hari ini sebelum kehabisan waktu.
- Batasi `freeze_count` maksimum (misal maksimal 2, sesuaikan) agar tidak infinite.

### Endpoint Lain

- `GET /streak/:userId` → return `current_streak`, `longest_streak`, `freeze_count`, `last_activity_date`, `status` (`active` / `at_risk` / `broken`), dan `hours_until_break` (berapa jam lagi sebelum streak hangus di hari itu).
- `GET /streak/:userId/history` → kalender aktivitas 30/60/90 hari terakhir, tandai hari mana yang checkin biasa, mana yang pakai freeze, dan mana yang bolong.

### Ketentuan Teknis Wajib

- Semua perhitungan "hari" harus berdasarkan **timezone user**, bukan timezone server.
- Checkin harus **idempotent** — panggil berkali-kali di hari yang sama tidak boleh menambah streak berkali-kali.
- Gunakan **database transaction/lock** untuk mencegah double-increment saat request datang bersamaan (multi-device).
- Sertakan validasi input dan error handling yang jelas (contoh: user tidak ditemukan, freeze tidak cukup, dll).
- Sertakan unit test untuk skenario: checkin normal, checkin dua kali di hari sama, checkin setelah 1 hari kosong dengan freeze tersedia, checkin setelah 1 hari kosong tanpa freeze, checkin setelah lebih dari 1 hari kosong.
- Tampilkan struktur folder project dan cara menjalankannya (`npm install`, migration, dll).

### Output yang Diharapkan

1. Skema migration database.
2. Kode endpoint lengkap dengan logika di atas.
3. Contoh request/response tiap endpoint.
4. Unit test untuk skenario-skenario di atas.

---

## Catatan Penggunaan
Isi bagian `[ISI: ...]` sesuai stack yang kamu pakai sebelum menempelkan prompt ini ke AI coding assistant. Kalau kamu beri tahu saya stack-nya sekarang, saya bisa langsung tuliskan kodenya di sini juga.
