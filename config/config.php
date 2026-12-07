<?php
// ===== Konfigurasi aplikasi =====
define('APP_NAME', 'SIMPUPUK');
define('APP_SUB', 'Sistem Informasi Manajemen Pupuk');
define('APP_INSTANSI', 'Dinas Pertanian Kabupaten Y');
define('KONFIRMASI_HARI', 3);               // batas hari konfirmasi kepala desa
define('MAX_UPLOAD_BYTES', 5 * 1024 * 1024); // 5 MB per foto bukti

// ===== Muat file .env (jika ada) =====
// Nilai di .env hanya dipakai bila variabel belum diset dari luar
// (di Docker, nilai dari docker-compose.yml yang dipakai).
$envFile = dirname(__DIR__) . '/.env';
if (is_readable($envFile)) {
    foreach (file($envFile, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES) as $line) {
        $line = trim($line);
        if ($line === '' || $line[0] === '#' || strpos($line, '=') === false) continue;
        [$key, $val] = array_map('trim', explode('=', $line, 2));
        if (getenv($key) === false) putenv("$key=$val");
    }
}

// ===== Database (dibaca dari environment, default Laragon) =====
define('DB_HOST', getenv('DB_HOST') ?: 'localhost');
define('DB_NAME', getenv('DB_NAME') ?: 'db_pupuk_kecamatan');
define('DB_USER', getenv('DB_USER') ?: 'root');
define('DB_PASS', getenv('DB_PASS') ?: '');

date_default_timezone_set('Asia/Jakarta');

// Ubah ke false saat sudah dipakai sungguhan (agar detail error tidak tampil)
define('DEBUG', true);
