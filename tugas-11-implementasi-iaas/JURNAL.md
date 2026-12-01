# Jurnal Proses — Tugas 11

## Pemilihan skenario otomasi
- Skenario dipilih & alasan: Kami memilih skenario backup otomatis terjadwal karena data operasional perusahaan sangat rentan hilang akibat kesalahan pengguna maupun gangguan sistem, sehingga pencadangan berkala menjadi kebutuhan paling mendasar pada sebuah server. Dalam pengujian yang kami lakukan pada kontainer Docker, kami menjalankan skrip otomasi yang menyalin sekaligus mengompres isi folder `/data/penting` ke dalam arsip `.tar.gz` di folder `/data/backup` setiap satu menit melalui penjadwal `cron`. Berdasarkan hasil pengujian kami, skenario ini berjalan konsisten dengan menghasilkan file arsip cadangan beserta catatan waktu eksekusinya pada file log, sehingga hasilnya mudah diperiksa dan dipastikan valid.

## Kendala saat build/run
- Kalau info dari teman kami, kendala yang terjadi mungkin karena typo.

## Bukti otomasi berjalan
Untuk membuktikan bahwa skenario backup otomatis yang kami pilih benar-benar berjalan sesuai rancangan pada `provision.sh`, kami menyalakan kontainer `foodgo-custom-vm` dan memeriksa log, daftar file cadangan, serta isi arsipnya secara langsung. Berikut rangkaian hasil pengamatan kami beserta bukti fotonya:

1. **Proses startup kontainer dan provisioning awal**

   ![Proses startup dan provisioning Docker](bukti/Run_Docker.png)

   **Hasil pengamatan dan penjelasan:** Saat kami menjalankan perintah `docker run --rm -it foodgo-custom-vm`, skrip `provision.sh` langsung bekerja otomatis layaknya skrip inisialisasi awal pada VM baru. Karena folder sumber `/data/penting` awalnya masih kosong, sistem membuat dua file contoh yaitu `data-operasional.txt` dan `aset.csv`, lalu langsung menjalankan backup pertama yang tersimpan di `/data/backup/backup-20261201-192944.tar.gz`. Setelah itu layanan penjadwal `cron` dinyalakan agar proses backup berikutnya berjalan otomatis setiap satu menit.

2. **Pembuktian eksekusi berkala pada file log**

   ![Catatan log eksekusi cron pada provision.log](bukti/Aktivasi_Backup.png)

   **Hasil pengamatan dan penjelasan:** Kami memeriksa isi catatan aktivitas di dalam kontainer yang sedang berjalan melalui perintah `docker exec 2dabedb0aa88 cat /opt/provision/provision.log`. Dari hasil pembacaan log, setelah proses provisioning selesai pada pukul `19:29:44`, layanan `cron` terbukti mengeksekusi skrip `/opt/provision/backup.sh` secara rutin setiap satu menit tepat pada detik ke `01`, mulai dari pukul `12:30:01` hingga `12:34:01`. Perbedaan angka jam `19:29` dengan `12:30` terjadi karena skrip awal mengikuti zona waktu lokal WIB (`TZ=Asia/Jakarta`), sedangkan proses latar belakang `cron` berjalan menggunakan waktu standar UTC yang berselisih tujuh jam, namun selisih waktu antar backup tetap konsisten satu menit sekali.

3. **Pembuktian file arsip cadangan terbentuk di folder tujuan**

   ![Daftar file arsip backup di dalam folder tujuan](bukti/List_Backup.png)

   **Hasil pengamatan dan penjelasan:** Untuk memastikan catatan pada log benar-benar menghasilkan file fisik, kami mengecek isi direktori tujuan lewat perintah `docker exec 2dabedb0aa88 ls -lh /data/backup`. Terlihat ada tujuh file arsip `.tar.gz` dengan ukuran masing-masing `212` byte dan total ukuran `28K`, yaitu satu file backup awal pukul `19:29` dan enam file tambahan yang tercipta bertahap dari pukul `19:30` sampai `19:35`. Hal ini membuktikan bahwa skenario pencadangan terjadwal kami tidak sekadar mencatat log, melainkan benar-benar membuat arsip cadangan baru setiap menit.

4. **Pembuktian isi arsip cadangan valid dan tidak kosong**

   ![Verifikasi isi arsip backup menggunakan tar](bukti/Contoh_Backup.png)

   **Hasil pengamatan dan penjelasan:** Sebagai tahap verifikasi terakhir, kami memeriksa isi salah satu file cadangan melalui perintah `docker exec 2dabedb0aa88 tar -tzf /data/backup/backup-20261201-192944.tar.gz`. Hasilnya menampilkan daftar file `./data-operasional.txt` dan `./aset.csv`, yang membuktikan bahwa seluruh data penting dari folder sumber berhasil dikemas dengan utuh dan tidak rusak, sehingga skenario backup otomatis yang kami pilih pada bagian sebelumnya terbukti berjalan baik dari awal inisialisasi hingga verifikasi hasil.

## Penjelasan fungsi tiap bagian provision.sh

Agar proses startup kontainer berjalan otomatis seperti server baru yang menyala, kami membagi skrip `provision.sh` ke dalam beberapa bagian sederhana berikut:

1. **Pengaturan awal keamanan skrip (baris 1 sampai 11):** Bagian ini menentukan bahwa skrip dijalankan memakai Bash dan langsung berhenti jika ada kesalahan atau variabel yang kosong, sehingga kesalahan kecil tidak dibiarkan berlanjut.
2. **Penentuan lokasi folder dan file (baris 13 sampai 17):** Bagian ini menyimpan nama alamat folder sumber `/data/penting`, folder tujuan `/data/backup`, file catatan `/opt/provision/provision.log`, skrip cadangan, dan file jadwal.
3. **Pembuatan folder dan pencatat aktivitas (baris 19 sampai 25):** Saat kontainer mulai menyala, skrip memastikan folder yang dibutuhkan sudah tersedia, lalu menyiapkan fungsi pencatat log agar setiap langkah tampil di layar sekaligus tersimpan ke file log.
4. **Pembuatan data contoh saat folder masih kosong (baris 27 sampai 31):** Jika folder `/data/penting` belum berisi apa pun ketika VM simulasi pertama kali menyala, skrip otomatis membuat dua file contoh yaitu `data-operasional.txt` dan `aset.csv` agar ada data yang bisa diuji untuk di-backup.
5. **Pembuatan dan eksekusi awal skrip backup (baris 33 sampai 50):** Bagian ini membuat skrip `/opt/provision/backup.sh` yang mengompres isi folder penting menjadi file `.tar.gz`, memberinya izin agar bisa dijalankan, lalu langsung menjalankannya sekali saat startup sehingga cadangan pertama langsung terbentuk.
6. **Pengaktifan jadwal otomatis cron (baris 52 sampai 62):** Bagian ini mendaftarkan jadwal agar skrip backup berjalan otomatis setiap satu menit, menyalakan layanan `cron`, dan mencatat ke log bahwa proses startup sudah selesai.
7. **Penahan agar kontainer tetap hidup (baris 64):** Perintah `tail -n 0 -f "$LOG_FILE"` membuat proses utama terus menunggu dan memantau file log, sehingga kontainer tidak langsung mati setelah startup selesai dan jadwal `cron` bisa terus bekerja di latar belakang.

### Apa yang terjadi jika salah satu baris dihapus

Jika baris terakhir yaitu `tail -n 0 -f "$LOG_FILE"` dihapus dari `provision.sh`, proses startup awal saat kontainer menyala tetap berjalan hingga selesai, mulai dari membuat folder, menyiapkan data contoh, membuat file backup pertama, hingga menyalakan layanan `cron`. Akan tetapi, begitu baris log `Provisioning selesai` tercetak, skrip `provision.sh` langsung berakhir karena tidak ada lagi proses yang menahan di layar depan. Karena kontainer Docker bergantung pada proses utama dari `ENTRYPOINT ["./provision.sh"]`, selesainya skrip tersebut membuat kontainer langsung berhenti dan keluar dengan sendirinya, sehingga layanan `cron` di dalamnya ikut mati dan backup otomatis setiap satu menit tidak pernah berjalan.

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
|1/12/2026|Gemini Hydrogen|Jelaskan tujuan dan definisi file provision.sh|File provision.sh adalah skrip shell (Bash) yang bertujuan untuk mengotomatiskan penyiapan dan konfigurasi awal server, virtual machine (VM), atau container (seperti pada Vagrant, Docker, atau cloud server). Skrip ini memastikan seluruh dependensi, aplikasi, dan pengaturan sistem terinstal secara konsisten tanpa perlu konfigurasi manual satu per satu.|Intinya, provision.sh ini sebagai alat pengecek kelengkapan seperti dependensi dan pengaturan secara konsisten agar kegiatan otomasi dapat dijalankan dengan lancar|

