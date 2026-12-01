#!/bin/bash
# Tugas 11 - Script Otomasi Perusahaan
#
# Pilih SATU skenario di bawah (atau buat versi kalian sendiri, jelaskan di README.md):
#   1. Backup otomatis terjadwal
#   2. Log rotation & cleanup
#   3. Health check periodik
#
# Skeleton ini memberi kerangka umum. Isi TODO sesuai skenario pilihan kelompok.

set -euo pipefail

LOG_FILE="/opt/provision/provision.log"
SOURCE_DIR="/data/penting"
BACKUP_DIR="/data/backup"
BACKUP_SCRIPT="/opt/provision/backup.sh"
CRON_FILE="/etc/cron.d/auto-backup"

mkdir -p "$(dirname "$LOG_FILE")" "$SOURCE_DIR" "$BACKUP_DIR"

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

log "Provisioning dimulai - simulasi VM baru menyala"

if [ -z "$(ls -A "$SOURCE_DIR")" ]; then
    echo "Data operasional perusahaan" > "$SOURCE_DIR/data-operasional.txt"
    echo "Daftar aset server" > "$SOURCE_DIR/aset.csv"
    log "Data contoh dibuat di $SOURCE_DIR"
fi

cat <<'EOF' > "$BACKUP_SCRIPT"
#!/bin/bash
set -euo pipefail

SOURCE_DIR="/data/penting"
BACKUP_DIR="/data/backup"
LOG_FILE="/opt/provision/provision.log"
TIMESTAMP="$(date '+%Y%m%d-%H%M%S')"
ARCHIVE_FILE="$BACKUP_DIR/backup-$TIMESTAMP.tar.gz"

mkdir -p "$BACKUP_DIR"
tar -czf "$ARCHIVE_FILE" -C "$SOURCE_DIR" .
echo "$(date '+%Y-%m-%d %H:%M:%S') - Backup berhasil dibuat: $ARCHIVE_FILE" | tee -a "$LOG_FILE"
EOF

chmod +x "$BACKUP_SCRIPT"

"$BACKUP_SCRIPT"

cat <<EOF > "$CRON_FILE"
SHELL=/bin/bash
PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
* * * * * root $BACKUP_SCRIPT >/dev/null 2>&1
EOF

chmod 0644 "$CRON_FILE"
service cron start

log "Cron backup otomatis aktif (berjalan setiap 1 menit)"
log "Provisioning selesai"

tail -n 0 -f "$LOG_FILE"
