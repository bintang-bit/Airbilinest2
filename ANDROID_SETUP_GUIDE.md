# Panduan Setup Android Development untuk Build APK

## 📋 Yang Perlu Didownload

| Software           | Download Link                        | Size  |
| ------------------ | ------------------------------------ | ----- |
| **Android Studio** | https://developer.android.com/studio | ~1 GB |

> **Note:** Android Studio sudah include JDK dan Android SDK, jadi Anda hanya perlu download 1 file ini.

---

## 🔧 Step-by-Step Setup

### Step 1: Download Android Studio

1. Buka: **https://developer.android.com/studio**
2. Klik tombol **"Download Android Studio"**
3. Accept license agreement
4. Download file `.exe` (Windows)

---

### Step 2: Install Android Studio

1. Jalankan file `.exe` yang sudah didownload
2. Pilih **"Standard"** installation (recommended)
3. Tunggu sampai selesai download components (~2-3 GB tambahan)
4. Setelah selesai, Android Studio akan terbuka

---

### Step 3: Buka SDK Manager

1. Di Android Studio:

   - **More Actions** → **SDK Manager**
   - Atau: **File** → **Settings** → **Languages & Frameworks** → **Android SDK**

2. Pastikan terinstall:

   - ✅ Android SDK Platform (minimal API 33)
   - ✅ Android SDK Build-Tools
   - ✅ Android SDK Command-line Tools
   - ✅ Android Emulator (optional, untuk testing)

3. **Catat lokasi SDK:**
   ```
   Biasanya: C:\Users\<username>\AppData\Local\Android\Sdk
   ```

---

### Step 4: Set Environment Variables

Buka **System Environment Variables**:

1. Klik kanan **This PC** → **Properties**
2. Klik **Advanced system settings**
3. Klik **Environment Variables**

**Tambahkan variables baru:**

| Variable       | Value                                           |
| -------------- | ----------------------------------------------- |
| `JAVA_HOME`    | `C:\Program Files\Android\Android Studio\jbr`   |
| `ANDROID_HOME` | `C:\Users\<username>\AppData\Local\Android\Sdk` |

**Edit PATH, tambahkan:**

```
%ANDROID_HOME%\platform-tools
%ANDROID_HOME%\cmdline-tools\latest\bin
```

---

### Step 5: Restart Terminal & Verify

Buka terminal/PowerShell baru, lalu jalankan:

```powershell
# Check Flutter
flutter doctor

# Check Java
java --version

# Check Android SDK
adb --version
```

---

### Step 6: Accept Android Licenses

```powershell
flutter doctor --android-licenses
```

Ketik `y` untuk accept semua licenses.

---

### Step 7: Build APK! 🎉

```powershell
cd d:\PRD\airbilinest
flutter build apk --release
```

APK akan tersedia di:

```
d:\PRD\airbilinest\build\app\outputs\flutter-apk\app-release.apk
```

---

## 🔍 Troubleshooting

### Error: JAVA_HOME not found

- Pastikan path JAVA_HOME benar (cek folder `jbr` di Android Studio)
- Alternatif path: `C:\Program Files\Android\Android Studio\jbr`

### Error: SDK not found

- Jalankan: `flutter config --android-sdk "C:\Users\<username>\AppData\Local\Android\Sdk"`

### Error: License not accepted

- Jalankan: `flutter doctor --android-licenses`

---

## ⏱️ Estimasi Waktu

| Task                     | Waktu       |
| ------------------------ | ----------- |
| Download Android Studio  | 10-30 menit |
| Install + SDK components | 20-40 menit |
| Setup environment        | 5 menit     |
| Build APK pertama        | 5-10 menit  |

**Total: ~45-90 menit** (tergantung kecepatan internet)

---

Setelah setup selesai, kabari saya dan kita bisa build APK bersama! 🚀
