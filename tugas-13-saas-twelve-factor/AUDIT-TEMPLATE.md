# Laporan Audit Twelve-Factor App — `bad_app.py`

**Kelompok:** WawanAwan

## Factor I — Codebase

**Temuan:** Pada `bad_app.py`, pengaturan lingkungan (alamat database, API key, dan folder log milik `developer-a`) masih ditulis langsung di dalam kode. Jika aplikasi dijalankan di laptop anggota lain atau di server produksi, isi kodenya harus diubah-ubah atau dibuat salinan terpisah. Padahal prinsip *Codebase* mengharuskan satu codebase di Git yang sama bisa dipakai untuk semua lingkungan deploy (dev, staging, produksi).

**Perbaikan:** Menjaga aplikasi dalam satu repositori Git utama untuk semua lingkungan deploy tanpa membuat salinan kode berbeda per server, serta memisahkan semua pengaturan lingkungan keluar dari kode ke environment variable pada `fixed_app.py`. File `bad_app.py` dibiarkan apa adanya sebagai bukti sebelum audit.

## Factor II — Dependencies

**Temuan:** Pada `bad_app.py` baris 12 terdapat `import requests`, tetapi tidak ada file `requirements.txt` yang mencatat library tersebut beserta versinya. Aplikasi menganggap package `requests` sudah pasti terpasang di sistem, sehingga berisiko error (`ModuleNotFoundError`) atau mengalami perbedaan perilaku saat dijalankan di mesin/server lain.

**Perbaikan:** Membuat file `app/requirements.txt` dengan versi library yang dikunci agar setiap lingkungan menginstal versi yang sama:

```text
requests==2.32.3
```

## Factor III — Config

**Temuan 1:** Terdapat kredensial dan endpoint yang ditulis langsung (*hardcoded*) di dalam `bad_app.py`:
- `DATABASE_URL` (`"postgresql://admin:SuperSecret123@db.internal.foodgo.com:5432/orders"`) di baris 14, bahkan dicetak utuh melalui `print()` di baris 36.
- `PAYMENT_API_KEY` (`"sk_live_4f9a8b2c1d3e4f5a6b7c8d9e0f1a2b3c"`) di baris 15.
- URL payment gateway (`"https://api.paymentgateway.example.com/v1/notify"`) di baris 23.

**Perbaikan 1:** Di `fixed_app.py`, kredensial dan endpoint dibaca dari environment variable menggunakan `os.environ.get(...)` melalui fungsi `get_required_env("DATABASE_URL")` dan `get_required_env("PAYMENT_API_KEY")` (yang langsung memunculkan error jika belum diisi), serta `PAYMENT_GATEWAY_URL` dan `REQUEST_TIMEOUT_SEC`. Saat startup, log hanya menampilkan bagian host database tanpa mencetak password.

Menyimpan config di environment variable lebih baik daripada hardcoded karena:
1. **Mencegah kebocoran kredensial:** Jika `DATABASE_URL` atau `PAYMENT_API_KEY` ditulis di kode lalu ter-commit ke repositori GitHub publik, siapa saja bisa melihat password database atau API key produksi dan menyalahgunakannya.
2. **Satu kode untuk banyak lingkungan:** Kode yang sama bisa memakai database lokal saat testing dan database asli di server produksi tanpa mengubah kode sumber.
3. **Mudah diperbarui:** Jika API key bocor atau alamat database berubah, cukup ubah environment variable di server lalu restart aplikasi tanpa edit kode.

**Temuan 2:** Terdapat path lokal yang ditulis langsung di `bad_app.py` baris 17, yaitu `LOG_PATH = "/Users/developer-a/foodgo/logs/app.log"`. Path tersebut mengasumsikan folder milik laptop `developer-a`, sehingga akan gagal (`FileNotFoundError`) saat dijalankan di Windows, server Linux, atau container PaaS.

**Perbaikan 2:** Menghapus `LOG_PATH` lokal dan mengubah fungsi `catat_log()` di `fixed_app.py` agar menulis log ke `stdout` (`sys.stdout`) memakai modul `logging` standar Python dengan level log yang dapat diatur melalui environment variable `LOG_LEVEL`. Dengan cara ini, log berjalan normal di semua sistem operasi dan otomatis tertangkap oleh platform PaaS/container.

## Ringkasan Perubahan di `fixed_app.py`

1. Menghapus `DATABASE_URL` dan `PAYMENT_API_KEY` yang hardcoded, diganti pembacaan environment variable wajib lewat `get_required_env()`.
2. Mengubah URL payment gateway (`PAYMENT_GATEWAY_URL`) dan batas waktu koneksi (`REQUEST_TIMEOUT_SEC`) agar bisa diatur lewat environment variable serta menambahkan parameter `timeout` pada `requests.post()`.
3. Menghapus path lokal `/Users/developer-a/foodgo/logs/app.log` dan mengganti `catat_log()` agar menulis log terformat ke `stdout` menggunakan modul `logging` (`LOG_LEVEL`).
4. Menghapus `print()` yang menampilkan `DATABASE_URL` beserta password-nya, diganti catatan log yang hanya menampilkan host database (`db_host`).
