# Jurnal Proses — Tugas 13

## Proses audit
- Pelanggaran yang ditemukan pertama kali vs yang baru ketemu setelah diskusi ulang: Pada pemeriksaan awal terhadap `bad_app.py`, kami langsung menemukan pelanggaran paling mencolok yaitu kredensial `DATABASE_URL` dan `PAYMENT_API_KEY` yang ditulis langsung di dalam kode, alamat `DATABASE_URL` beserta kata sandinya ikut dicetak ke layar saat startup, path file log `/Users/developer-a/foodgo/logs/app.log` mengasumsikan lokasi folder lokal developer tertentu, serta pustaka `requests` dipakai tanpa file `requirements.txt`. Setelah kami berdiskusi ulang dan membandingkannya dengan prinsip Codebase, Dependencies, dan Config pada Twelve-Factor App, kami baru menyadari celah tambahan yang ikut kami perbaiki di `fixed_app.py`, yaitu URL endpoint payment gateway dan pengaturan timeout pada `requests.post` yang sebelumnya juga masih tetap dan rawan menggantung tanpa batas, perlunya validasi eksplisit lewat fungsi `get_required_env` sehingga program langsung memunculkan error bertipe `RuntimeError` jika `DATABASE_URL` atau `PAYMENT_API_KEY` belum dikonfigurasi, penyaringan `DATABASE_URL` agar hanya menampilkan host DB di log sebagaimana terlihat pada `bukti/Fixedapp.png`, serta perlunya mengisolasi isi `requirements.txt` agar hanya mencantumkan paket yang benar-benar dipakai aplikasi dan bukan seluruh paket global laptop.

![Bukti fixed_app.py berjalan](bukti/Fixedapp.png)

## Proses perbaikan
- Kendala saat membuat `fixed_app.py`: Saat pertama kali menguji `fixed_app.py`, kami sempat mendapati error bertipe `RuntimeError` karena variabel `DATABASE_URL` belum disetel di terminal, sehingga kami perlu mengatur environment variable terlebih dahulu di PowerShell sebelum menjalankan program. Selain itu, kami juga sempat menyesuaikan cara menampilkan target database pada log agar kata sandi di dalam `DATABASE_URL` tidak ikut tercetak seperti pada `bad_app.py`, dengan mengambil bagian host setelah tanda `@`. Kendala terakhir terjadi saat membuat `requirements.txt` melalui `pip freeze` di PowerShell, karena seluruh 111 paket global laptop ikut masuk dan encoding file terbawa UTF-16, sehingga kami merapikannya agar hanya berisi `requests==2.33.1` dengan format UTF-8 yang lebih ringan dan portabel.

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| ... | ... | ... | ... | ... |
