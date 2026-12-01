# Jurnal Proses — Tugas 15

## Pemilihan konsep integrasi
- Konsep dari Tugas 1-7 yang diintegrasikan & alasannya: Kami mengintegrasikan konsep Message Queue dari Tugas 4 menggunakan RabbitMQ sebagai perantara antara pengirim data sensor (`sensor_publisher.py`) dengan pemroses penyimpanan (`consumer_to_storage.py`) menuju object storage MinIO. Kami memilih konsep ini karena pada skenario Smart City pengiriman data dari banyak sensor terjadi terus menerus, sehingga pemisahan proses secara asinkron memastikan sensor tetap bisa mengirim data tanpa gagal meskipun layanan penyimpan atau pemroses sedang sibuk, lambat, atau sempat berhenti sementara.

## Kendala end-to-end
- Saat menjalankan `docker compose up -d` untuk pertama kali, image `minio/minio` dari bawaan konfigurasi gagal diunduh dengan pesan `pull access denied`, sehingga kami mengganti baris `image` pada `docker-compose.yml` ke `cgr.dev/chainguard/minio:latest` sampai MinIO dan RabbitMQ dapat menyala bersama.
- Saat mencoba menjalankan `consumer_to_storage.py`, muncul error `ModuleNotFoundError: No module named 'pika'` karena pustaka pada `requirements.txt` belum dipasang, lalu kami juga sempat keliru menempelkan perintah terminal ke awal berkas `consumer_to_storage.py` hingga memicu `SyntaxError`, yang akhirnya kami atasi dengan membersihkan berkas tersebut serta membuat lingkungan `venv` dan memasang `pika==1.3.2` serta `minio==7.2.7`.

## Skenario gangguan (consumer mati lalu nyala lagi)
- Hasil pengamatan: Pengujian end-to-end dan skenario gangguan kami jalankan secara bertahap dengan hasil sebagai berikut:
  1. **Kondisi normal sebelum gangguan:** Saat `sensor_publisher.py` dan `consumer_to_storage.py` berjalan bersamaan, dashboard RabbitMQ menunjukkan 4 koneksi aktif (tiga koneksi dari thread sensor dan satu koneksi dari consumer) dengan `Consumers: 1`, `Ready: 0`, laju `Publish: 0.80/s`, dan `Deliver (manual ack): 0.80/s`, yang berarti data langsung diproses begitu masuk. Hasil simpanannya terlihat pada dashboard MinIO di bucket `smart-city-data` yang membentuk folder `sensor-lampu-01`, `sensor-parkir-01`, dan `sensor-udara-01` berisi file JSON per sensor.
  2. **Saat consumer dimatikan:** Ketika `consumer_to_storage.py` kami hentikan, jumlah koneksi turun menjadi 3 dan `Consumers` berubah menjadi `0`, sedangkan ketiga sensor tetap mengirim data dengan laju sekitar `1.0/s`. Pada grafik RabbitMQ terlihat pesan tidak hilang melainkan aman menumpuk di antrean (`Ready: 26`, `Total: 26`, `Deliver: 0.00/s`) karena queue memakai `durable=True` dan pesan dikirim dengan `delivery_mode=2`.
  3. **Saat consumer dinyalakan kembali:** Begitu `consumer_to_storage.py` dijalankan lagi, jumlah `Consumers` kembali menjadi `1`. Antrean yang sempat mencapai sekitar 60 pesan langsung diproses cepat dengan laju `Deliver (manual ack): 3.2/s` dan `Consumer ack: 3.4/s` hingga antrean kembali kosong (`Ready: 0`, `Total: 0`), dan seluruh pesan yang sempat tertunda berhasil tersimpan sebagai object JSON di MinIO.

  **1. Kondisi normal di RabbitMQ sebelum consumer dimatikan:**

  ![Overview RabbitMQ kondisi normal sebelum consumer dimatikan](bukti/Rmq_Overview.png)

  **2. Contoh koneksi sensor dan consumer yang sedang terhubung di RabbitMQ:**

  ![Daftar empat koneksi aktif di RabbitMQ](bukti/Rmq_Connection.png)

  **3. Hasil penyimpanan data sensor yang sudah masuk ke MinIO:**

  ![Bucket smart-city-data di MinIO berisi tiga folder sensor](bukti/Minio.png)

  **4. Contoh isi file JSON yang berhasil tersimpan di MinIO:**

  ![Contoh daftar file JSON di folder sensor-lampu-01](bukti/Contohisi.png)

  **5. Contoh ketika antrean menumpuk karena salah satu kode dimatikan:**

  ![Antrean RabbitMQ menumpuk saat consumer mati](bukti/Rmq_Antrianmenumpuk.png)

  **6. Contoh ketika antrean langsung diproses lagi setelah kode consumer dinyalakan kembali:**

  ![Antrean RabbitMQ diproses hingga kembali nol setelah consumer menyala](bukti/Rmq_Antriandiproses.png)

## Refleksi Akhir Semester
- Bagian tersulit sepanjang semester: Bagian yang paling menantang bagi kami adalah memastikan berbagai komponen yang berjalan di lingkungan berbeda dapat terhubung dengan benar tanpa bentrok konfigurasi, seperti menyamakan path dan versi Python pada deployment PaaS, memisahkan kredensial ke environment variable, serta memecahkan masalah image Docker yang sudah tidak tersedia saat integrasi akhir.
- Bagaimana 15 tugas saling terhubung (dari sudut pandang kelompok kami): Dari rangkaian tugas sepanjang semester, kami melihat alurnya berjalan berurutan mulai dari konsep dasar komunikasi dan koordinasi antar proses pada sistem terdistribusi di bagian awal, lalu berlanjut ke cara menjalankan dan mengelola layanan di cloud melalui model IaaS, PaaS, prinsip Twelve-Factor App, serta keamanan kredensial, hingga akhirnya seluruh pemahaman tersebut kami gabungkan pada prototipe Smart City yang memakai kontainer, antrean pesan asinkron, dan object storage mirip cloud.

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| 1/12/2026 | Gemini Hydrogen | Bagaimana cara mengatasi error pull access denied minio/minio di docker-compose dan langkah pengujian skenario gangguan | Menjelaskan bahwa image `minio/minio` telah ditarik dari Docker Hub dan menyarankan alternatif `cgr.dev/chainguard/minio:latest`, menjelaskan pembuatan `venv` serta panduan pengujian end-to-end dengan mematikan lalu menyalakan consumer. | Kami memperbarui `docker-compose.yml`, memasang dependensi di `venv`, menjalankan pengujian skenario gangguan secara langsung, serta mencatat hasil pengamatan dan bukti screenshot di jurnal ini. |
