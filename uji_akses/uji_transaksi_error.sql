-- ============================================================================
-- UJI DEMO LANGSUNG: SIMULASI ERROR TRANSAKSI (ERROR 1062 & ROLLBACK)
-- Tujuan : Menunjukkan pesan error merah secara langsung saat live demo
--          lalu membuktikan UPDATE & INSERT dibatalkan bersama lewat ROLLBACK.
-- ============================================================================
USE db_animelist;

-- Kondisi awal sebelum transaksi gagal (skor milik (1, 6) = 9)
SELECT id_pengguna, id_anime, status, skor FROM daftar_tontonan WHERE id_pengguna = 1 AND id_anime = 6;

START TRANSACTION;
    -- Langkah 1: UPDATE berhasil sementara di dalam transaksi
    UPDATE daftar_tontonan
    SET skor = 2
    WHERE id_pengguna = 1 AND id_anime = 6;

    -- Langkah 2: INSERT gagal dengan ERROR 1062 (Duplicate entry '1-6' for key 'uk_ulasan_user_anime')
    INSERT INTO ulasan (id_pengguna, id_anime, isi_ulasan, rekomendasi)
    VALUES (1, 6, 'Ulasan duplikat pemicu ERROR 1062 saat live demo.', 'Not Recommended');

-- Jalankan ROLLBACK setelah ERROR 1062 muncul:
ROLLBACK;

-- Verifikasi pasca-ROLLBACK: skor kembali utuh menjadi 9 (tidak berubah jadi 2)
SELECT id_pengguna, id_anime, status, skor FROM daftar_tontonan WHERE id_pengguna = 1 AND id_anime = 6;
