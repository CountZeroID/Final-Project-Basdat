-- ============================================================================
-- UJI AKSES PERAN: ANALITIK / REPORTING ('analis_animelist'@'localhost')
-- Password : AnalisAnime2026!
-- Tujuan   : Membuktikan analis bersifat Read-Only (hanya SELECT).
-- Catatan  : Jalankan setelah login sebagai analis_animelist.
--            Baris bertanda [HARUS GAGAL] memang sengaja menghasilkan ERROR 1142.
-- ============================================================================
USE db_animelist;

-- 1. Cek hak akses aktif
SHOW GRANTS FOR CURRENT_USER();

-- 2. [HARUS BERHASIL] Membaca view & menjalankan kueri analitik
SELECT * FROM v_katalog_anime ORDER BY skor_rata_rata DESC LIMIT 10;
SELECT status, COUNT(*) AS jumlah FROM daftar_tontonan GROUP BY status;

-- 3. [HARUS GAGAL: ERROR 1142] Analis dilarang INSERT, UPDATE, dan DELETE
INSERT INTO genre (nama_genre) VALUES ('Test_Gagal');
UPDATE daftar_tontonan SET skor = 1 WHERE id_pengguna = 1 AND id_anime = 1;
DELETE FROM anime WHERE id_anime = 1;
