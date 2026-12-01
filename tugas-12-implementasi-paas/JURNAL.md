# Jurnal Proses — Tugas 12

## Platform PaaS dipilih
- Nama platform & alasan: Kami memilih PythonAnywhere dengan paket gratis Beginner karena tidak memerlukan kartu kredit serta sangat sesuai untuk menjalankan aplikasi Flask sederhana pada `app.py`. Kode kami hanya terdiri dari dua endpoint ringan yaitu `/` dan `/health` berbasis WSGI tanpa ketergantungan database maupun proses latar belakang khusus, sehingga mudah dikonfigurasi langsung melalui tab Web dan file WSGI di dashboard tanpa perlu mengurus sistem operasi, web server, atau HTTPS secara manual. Selain itu, PythonAnywhere menjaga aplikasi tetap aktif selama masa berlaku tiga bulan tanpa mode tidur otomatis, sehingga link publik kami siap diakses kapan saja saat jadwal penilaian.

## Kendala saat deploy
- Error build/start yang ditemui dan cara mengatasinya: ...

## Link aplikasi aktif
- https://yogaperkasad.pythonanywhere.com/

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| 1/12/2026 | Gemini Hydrogen | vercel atau github page gabisa kah | GitHub Pages hanya melayani situs statis sehingga tidak bisa menjalankan Flask, sedangkan Vercel berjalan sebagai Serverless Function yang membutuhkan penyesuaian konfigurasi serta tidak memakai gunicorn, sehingga Render atau PythonAnywhere lebih sesuai untuk struktur tugas ini. | Dari penjelasan tersebut kami memahami perbedaan antara static hosting, serverless, dan PaaS untuk aplikasi Python, lalu memutuskan memilih PythonAnywhere paket gratis Beginner yang langsung mendukung Flask dan WSGI. |
