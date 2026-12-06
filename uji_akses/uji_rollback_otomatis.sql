-- ============================================================================
-- UJI ROLLBACK OTOMATIS SAAT ERROR (ERROR 1062 / 1265) VIA STORED PROCEDURE
-- Prasyarat : db_animelist.sql sudah dijalankan (baris ulasan (1,6) sudah ada dari Bagian 7B)
-- Cara pakai: impor FILE INI lewat tab "Import" phpMyAdmin, atau jalankan
--             seluruhnya sekaligus di MySQL Workbench / terminal mysql.
--             JANGAN ditempel ke kotak query phpMyAdmin (DELIMITER tidak didukung di sana).
-- ============================================================================
USE db_animelist;

DROP PROCEDURE IF EXISTS sp_simulasi_rollback_error;

DELIMITER $$
CREATE PROCEDURE sp_simulasi_rollback_error()
BEGIN
    -- Handler ini menangkap error apa pun (1062 duplicate key, 1265 data truncated, dll.)
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'ERROR TERTANGKAP -> ROLLBACK OTOMATIS BERHASIL (UPDATE skor dibatalkan)' AS status_transaksi;
    END;

    START TRANSACTION;
        -- Langkah 1: Ubah skor dari 9 menjadi 1 (belum di-commit)
        UPDATE daftar_tontonan
        SET skor = 1
        WHERE id_pengguna = 1 AND id_anime = 6;

        -- Langkah 2: Sengaja sisipkan ulasan duplikat (id_pengguna=1, id_anime=6) -> memicu ERROR 1062!
        INSERT INTO ulasan (id_pengguna, id_anime, isi_ulasan, rekomendasi)
        VALUES (1, 6, 'Ulasan duplikat yang memicu ERROR 1062.', 'Not Recommended');
    COMMIT;
END$$
DELIMITER ;

CALL sp_simulasi_rollback_error();

-- Verifikasi: skor tetap utuh 9 (tidak menjadi 1) dan ulasan (1,6) tetap berjumlah 1
SELECT 'AFTER ROLLBACK OTOMATIS' AS tahap, id_pengguna, id_anime, status, skor
FROM daftar_tontonan WHERE id_pengguna = 1 AND id_anime = 6;
SELECT 'AFTER ROLLBACK OTOMATIS (ulasan)' AS tahap, COUNT(*) AS jumlah_ulasan_1_6
FROM ulasan WHERE id_pengguna = 1 AND id_anime = 6;

DROP PROCEDURE IF EXISTS sp_simulasi_rollback_error;
