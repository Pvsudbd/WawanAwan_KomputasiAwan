import logging
import os
import sys
import requests

logging.basicConfig(
    level=os.environ.get("LOG_LEVEL", "INFO"),
    format="%(asctime)s [%(levelname)s] %(message)s",
    stream=sys.stdout,
)
logger = logging.getLogger("foodgo")


def get_required_env(name: str) -> str:
    """Ambil environment variable wajib dan gagal secara eksplisit jika belum diset."""
    value = os.environ.get(name)
    if not value:
        raise RuntimeError(f"Environment variable wajib '{name}' belum dikonfigurasi.")
    return value


def kirim_notifikasi_pembayaran(user_id: str, jumlah: int) -> int:
    """Kirim notifikasi ke payment gateway eksternal memakai config dari environment."""
    payment_api_key = get_required_env("PAYMENT_API_KEY")
    gateway_url = os.environ.get(
        "PAYMENT_GATEWAY_URL",
        "https://api.paymentgateway.example.com/v1/notify",
    )
    timeout_sec = float(os.environ.get("REQUEST_TIMEOUT_SEC", "5.0"))

    response = requests.post(
        gateway_url,
        headers={"Authorization": f"Bearer {payment_api_key}"},
        json={"user_id": user_id, "jumlah": jumlah},
        timeout=timeout_sec,
    )
    return response.status_code


def catat_log(pesan: str) -> None:
    """Catat log ke stdout (portabel di semua lingkungan tanpa path lokal hardcoded)."""
    logger.info(pesan)


if __name__ == "__main__":
    database_url = get_required_env("DATABASE_URL")
    # Validasi keberadaan config tanpa mencetak kredensial mentah ke log
    db_host = database_url.split("@")[-1] if "@" in database_url else "configured"
    catat_log(f"Aplikasi dimulai (target DB: {db_host})")
