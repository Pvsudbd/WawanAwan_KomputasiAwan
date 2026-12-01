# Jurnal Proses — Tugas 14

## Hasil scan Gitleaks
- Temuan (jika ada) dan bagaimana ditindaklanjuti: Dari hasil pemindaian seluruh riwayat commit menggunakan `gitleaks detect` yang tersimpan pada `bukti/gitleaks-report.json`, kami mendapati dua temuan `stripe-access-token` yaitu pada `tugas-13-saas-twelve-factor/app/bad_app.py` baris 16 dan kutipannya pada `tugas-13-saas-twelve-factor/AUDIT-TEMPLATE.md` baris 25. Setelah kami periksa, kedua temuan tersebut merupakan token contoh latihan dari Tugas 13 dan bukan kredensial aktif, sehingga file `bad_app.py` tetap kami biarkan sebagai bukti awal, sedangkan pada pengembangan kode kami memastikan kredensial tidak ditulis langsung ke kode dengan memakai `.gitignore` dan file contoh `.env.example`.

**Bukti foto hasil scan Gitleaks:**

![Hasil scan Gitleaks pada riwayat commit](bukti/Gitleaks.png)

## Kendala setup GitHub Secrets/Actions
- Saat memasang `gitleaks` lewat `winget`, terminal PowerShell yang sedang terbuka sempat belum mengenali perintah `gitleaks` sebelum variabel `Path` dimuat ulang, dan kami juga sempat menjalankan perintah scan dari subfolder tugas sebelumnya sebelum pindah ke root repositori.
- Setelah membuat secret `API_RAHASIA_TELKOM_TAKUTNYAAA` di pengaturan repositori dan memperbarui file workflow `.github/workflows/tugas-14-ci-example.yml`, workflow belum langsung berjalan otomatis karena pemicu `paths` dibatasi ke `tugas-14-keamanan-cloud/**`. Selain itu, saat kami menekan tombol `Re-run all jobs` pada run lama nomor 1, GitHub masih menjalankan commit lama dengan `DUMMY_API_KEY`, sehingga kami kembali ke halaman daftar workflow dan memicunya lewat tombol `Run workflow` hingga log baru berhasil keluar dengan `Panjang API key yang dipakai: 16 karakter`, `Server menerima header: Authorization=***`, dan `Status simulasi API: 200 OK`.

**Bukti foto pembuatan secret pada GitHub Settings:**

![Repository secret API_RAHASIA_TELKOM_TAKUTNYAAA di GitHub Settings](bukti/Bukti_Y.png)

**Bukti foto log GitHub Actions saat memakai secret:**

![Log GitHub Actions membuktikan secret otomatis disensor menjadi ***](bukti/BuktiSecretEnv.png)

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| 1/12/2026 | Gemini Hydrogen | Kasih aku tutorial ngerjain tugas 14 yang di Readme.md dan bantu jelaskan cara menguji GitHub Secrets di workflow | Memberikan panduan instalasi Gitleaks di Windows, langkah pembuatan repository secret, contoh simulasi pemanggilan HTTP lokal di workflow agar efek sensor log terlihat, serta cara memicu `Run workflow` untuk commit terbaru. | Kami mengikuti panduan tersebut untuk memindai riwayat commit dengan Gitleaks, membuat secret `API_RAHASIA_TELKOM_TAKUTNYAAA`, menjalankan workflow di tab Actions, lalu mendokumentasikan hasil temuan dan kendala nyatanya pada jurnal ini. |
