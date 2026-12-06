-- ============================================================================
-- UJI AKSES PERAN: ADMIN DATABASE ('admin_animelist'@'localhost')
-- Password : AdminAnime2026!
-- Tujuan   : Membuktikan admin memiliki hak penuh pada db_animelist.*
-- ============================================================================
USE db_animelist;

-- 1. Cek hak akses aktif
SHOW GRANTS FOR CURRENT_USER();

-- 2. Operasi baca & tulis katalog berhasil
SELECT COUNT(*) AS total_anime FROM anime;
SELECT * FROM v_katalog_anime LIMIT 5;

-- 3. Uji DDL sementara (membuat & menghapus view uji) berhasil untuk Admin
CREATE OR REPLACE VIEW v_uji_admin AS
SELECT id_anime, judul, tahun_tayang FROM anime WHERE tahun_tayang >= 2022;

SELECT * FROM v_uji_admin LIMIT 5;
DROP VIEW v_uji_admin;
