# Let's create a beautiful Markdown file (.md) that documents the colors from the image.
# Colors provided in the image:
# Row 1: #1E88E5, #42A5F5, #64B5F6, #90CAF9
# Row 2: #E3F2FD, #0D47A1, #EFFFFF (Looks like #EFFFFF or similar, let's look closer at image: #EFFFFF? Wait, it says #EFFFFF but it's a white/light blue tint, actually #FFFFFF or #EFFFFF, let's write it exactly as shown: #EFFFFF), #E8F0FE

colors = [
    {"hex": "#1E88E5", "name": "Dodger Blue / Premium Blue"},
    {"hex": "#42A5F5", "name": "Material Blue / Vivid Blue"},
    {"hex": "#64B5F6", "name": "Sky Blue / Soft Blue"},
    {"hex": "#90CAF9", "name": "Light Blue / Pastel Blue"},
    {"hex": "#E3F2FD", "name": "Ice Blue / Ultra Light Blue"},
    {"hex": "#0D47A1", "name": "Dark Blue / Navy Blue"},
    {"hex": "#EFFFFF", "name": "Mint Ice / Very Light Cyan-White"},
    {"hex": "#E8F0FE", "name": "Google Blue Tint / Soft Lavender Blue"}
]

md_content = """# Palet Warna (Color Palette)

Berikut adalah dokumentasi kode warna berdasarkan gambar yang Anda berikan. Palet ini didominasi oleh warna biru profesional dan variasi warna cerah/latar belakang (light tints).

## Ringkasan Palet Warna

| Warna | Kode HEX | Nama Estimasi | Penggunaan Kreatif |
| :---: | :---: | :--- | :--- |
| <img src="https://via.placeholder.com/15/1E88E5/1E88E5.png" width="15" height="15"> | `#1E88E5` | Blue (Medium-Dark) | Tombol Utama (Primary Button), Link |
| <img src="https://via.placeholder.com/15/42A5F5/42A5F5.png" width="15" height="15"> | `#42A5F5` | Material Blue | Aksen, Sorotan Utama (Highlight) |
| <img src="https://via.placeholder.com/15/64B5F6/64B5F6.png" width="15" height="15"> | `#64B5F6` | Sky Blue | Komponen Card, Tag / Badge |
| <img src="https://via.placeholder.com/15/90CAF9/90CAF9.png" width="15" height="15"> | `#90CAF9` | Light Pastel Blue | Border aktif, Latar belakang elemen kecil |
| <img src="https://via.placeholder.com/15/E3F2FD/E3F2FD.png" width="15" height="15"> | `#E3F2FD` | Ice Blue / Tint | Latar belakang Card, Alert Info |
| <img src="https://via.placeholder.com/15/0D47A1/0D47A1.png" width="15" height="15"> | `#0D47A1` | Navy / Deep Blue | Teks Utama, Header, Branding Kuat |
| <img src="https://via.placeholder.com/15/EFFFFF/EFFFFF.png" width="15" height="15"> | `#EFFFFF` | Cyan Ice / White | Latar belakang halaman bersih, Area Input |
| <img src="https://via.placeholder.com/15/E8F0FE/E8F0FE.png" width="15" height="15"> | `#E8F0FE` | Soft Google Blue | State Hover, Latar belakang form terpilih |

---

## Representasi Visual (Format Kode HTML/CSS)

Jika Anda ingin menggunakannya langsung dalam proyek web, Anda bisa menyalin variabel CSS berikut: