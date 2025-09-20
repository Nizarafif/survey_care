# Puskesmas Care 📱

Aplikasi Flutter modern untuk survei kepuasan pasien di Puskesmas dengan desain yang clean, minimalis, dan user-friendly.

## ✨ Fitur Utama

### 🔐 Autentikasi

- **Login & Registrasi** dengan validasi form
- **Role-based access** (Admin & Pasien)
- **Session management** dengan SharedPreferences

### 📊 Survei Kepuasan

- **5 Klaster Layanan Kesehatan**:
  - Cluster I: Manajemen
  - Cluster II: Ibu & Anak
  - Cluster III: Dewasa & Lansia
  - Cluster IV: Penanggulangan Penyakit
  - Cluster V: Lintas Klaster
- **Rating bintang interaktif** (1-5 bintang)
- **Feedback terbuka** untuk saran perbaikan
- **Validasi form** yang komprehensif

### 📈 Dashboard Admin

- **Statistik real-time** hasil survei
- **Grafik interaktif** dengan fl_chart
- **Rekap kepuasan** per klaster
- **Trend bulanan** dengan visualisasi

### 📱 QR Code Scanner

- **Scan QR Code** untuk akses cepat survei
- **Input manual** sebagai alternatif
- **Integrasi langsung** dengan form survei

### 🎨 UI/UX Modern

- **Desain Material 3** dengan tema hijau toska
- **Google Fonts** (Poppins) untuk tipografi
- **Animasi Lottie** yang smooth
- **Responsive design** untuk berbagai ukuran layar

## 🛠️ Teknologi

- **Flutter 3.x** - Framework utama
- **Provider** - State management
- **SharedPreferences** - Local storage
- **sqflite** - Database lokal
- **fl_chart** - Grafik dan chart
- **qr_code_scanner** - QR code scanning
- **lottie** - Animasi
- **google_fonts** - Tipografi

## 📁 Struktur Project

```
lib/
├── models/           # Data models
├── providers/        # State management
├── pages/           # UI pages
│   ├── auth/        # Login & Register
│   ├── home/        # Home screen
│   ├── survey/      # Survey form
│   ├── admin/       # Admin dashboard
│   ├── qr/          # QR scanner
│   └── onboarding/  # Onboarding
├── widgets/         # Reusable widgets
├── services/        # API & business logic
└── utils/           # Utilities & theme
```

## 🚀 Cara Menjalankan

1. **Clone repository**

   ```bash
   git clone <repository-url>
   cd survey_care
   ```

2. **Install dependencies**

   ```bash
   flutter pub get
   ```

3. **Run aplikasi**
   ```bash
   flutter run
   ```

## 👤 Demo Credentials

### Admin

- **Email**: admin@puskesmas.com
- **Password**: 123456

### Pasien

- **Email**: pasien@puskesmas.com
- **Password**: 123456

## 📱 Screenshots

### Onboarding & Login

- Splash screen dengan animasi
- Onboarding 4 halaman dengan Lottie
- Form login/register yang elegan

### Home & Survei

- Home screen dengan 5 klaster layanan
- Form survei dengan rating bintang
- QR scanner untuk akses cepat

### Dashboard Admin

- Statistik overview dengan cards
- Grafik kepuasan per klaster
- Trend bulanan dengan line chart

## 🎯 Fitur Mendatang

- [ ] **Notifikasi push** untuk reminder survei
- [ ] **Multi-bahasa** (Indonesia + bahasa lokal)
- [ ] **Export data** ke Excel/PDF
- [ ] **Offline mode** dengan sync
- [ ] **Analytics** mendalam
- [ ] **API integration** dengan backend

## 🤝 Kontribusi

1. Fork repository
2. Buat feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit changes (`git commit -m 'Add AmazingFeature'`)
4. Push ke branch (`git push origin feature/AmazingFeature`)
5. Buat Pull Request

## 📄 Lisensi

Distributed under the MIT License. See `LICENSE` for more information.

## 📞 Kontak

- **Developer**: [Your Name]
- **Email**: [your.email@example.com]
- **Project Link**: [https://github.com/yourusername/survey_care](https://github.com/yourusername/survey_care)

---

**Puskesmas Care** - _Suara Anda, Mutu Kami_ 🏥✨
