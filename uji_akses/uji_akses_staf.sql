-- ============================================================================
-- UJI AKSES PERAN: STAF OPERASIONAL ('staf_animelist'@'localhost')
-- Password : StafAnime2026!
-- Tujuan   : Membuktikan staf bisa SELECT/INSERT/UPDATE, namun ditolak DELETE
--            pada tabel transaksi (daftar_tontonan, ulasan) & ditolak DROP.
-- Catatan  : Jalankan baris-baris ini setelah login sebagai staf_animelist.
--            Baris bertanda [HARUS GAGAL] memang sengaja menghasilkan ERROR 1142.
-- ============================================================================
USE db_animelist;

-- 1. Cek hak akses aktif
SHOW GRANTS FOR CURRENT_USER();

-- 2. [HARUS BERHASIL] Membaca katalog & mengubah progres tontonan
SELECT * FROM v_aktivitas_pengguna LIMIT 5;

UPDATE daftar_tontonan
SET episode_ditonton = episode_ditonton
WHERE id_pengguna = 1 AND id_anime = 1;

-- 3. [HARUS GAGAL: ERROR 1142] DELETE pada daftar_tontonan & ulasan sudah di-REVOKE
DELETE FROM daftar_tontonan WHERE id_pengguna = 1 AND id_anime = 1;
DELETE FROM ulasan WHERE id_pengguna = 1 AND id_anime = 1;

-- 4. [HARUS GAGAL: ERROR 1142] Staf dilarang mengubah struktur tabel
DROP TABLE ulasan;
