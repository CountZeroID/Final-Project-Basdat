-- ============================================================================
-- PROYEK AKHIR BASIS DATA (PERTEMUAN 9 - 14)
-- Studi Kasus : db_animelist (Sistem Katalog & Pelacakan Tontonan Anime)
-- Engine      : InnoDB | Charset: utf8mb4 | Normalisasi: 3NF (8 Tabel)
-- ============================================================================

-- ============================================================================
-- BAGIAN 0: RESET LINGKUNGAN (AGAR SKRIP AMAN DIJALANKAN ULANG TANPA ERROR)
-- ============================================================================
DROP DATABASE IF EXISTS db_animelist;
DROP USER IF EXISTS 'member_app'@'localhost';
FLUSH PRIVILEGES;

-- ============================================================================
-- BAGIAN 1: DDL — PEMBUATAN DATABASE & 8 TABEL RELASIONAL (3NF)
-- ============================================================================
CREATE DATABASE db_animelist CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE db_animelist;

-- 1. Tabel Master Referensi: Genre
CREATE TABLE genre (
    id_genre INT AUTO_INCREMENT PRIMARY KEY,
    nama_genre VARCHAR(30) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- 2. Tabel Master Referensi: Studio
CREATE TABLE studio (
    id_studio INT AUTO_INCREMENT PRIMARY KEY,
    nama_studio VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- 3. Tabel Entitas Utama: Pengguna
CREATE TABLE pengguna (
    id_pengguna INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(30) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 4. Tabel Entitas Utama: Anime
CREATE TABLE anime (
    id_anime INT AUTO_INCREMENT PRIMARY KEY,
    judul VARCHAR(150) NOT NULL,
    judul_jepang VARCHAR(150) NULL,
    tipe ENUM('TV', 'Movie', 'OVA', 'ONA', 'Special') NOT NULL,
    jumlah_episode SMALLINT NULL CHECK (jumlah_episode > 0),
    status_tayang ENUM('Not Yet Aired', 'Currently Airing', 'Finished Airing') NOT NULL,
    musim ENUM('Winter', 'Spring', 'Summer', 'Fall') NULL,
    tahun_tayang SMALLINT NULL,
    UNIQUE KEY uk_judul_tahun (judul, tahun_tayang)
) ENGINE=InnoDB;

-- 5. Tabel Junction M:N: Anime <-> Genre
CREATE TABLE anime_genre (
    id_anime INT NOT NULL,
    id_genre INT NOT NULL,
    PRIMARY KEY (id_anime, id_genre),
    CONSTRAINT fk_ag_anime FOREIGN KEY (id_anime) REFERENCES anime(id_anime) ON DELETE CASCADE,
    CONSTRAINT fk_ag_genre FOREIGN KEY (id_genre) REFERENCES genre(id_genre) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 6. Tabel Junction M:N: Anime <-> Studio
CREATE TABLE anime_studio (
    id_anime INT NOT NULL,
    id_studio INT NOT NULL,
    PRIMARY KEY (id_anime, id_studio),
    CONSTRAINT fk_as_anime FOREIGN KEY (id_anime) REFERENCES anime(id_anime) ON DELETE CASCADE,
    CONSTRAINT fk_as_studio FOREIGN KEY (id_studio) REFERENCES studio(id_studio) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 7. Tabel Transaksi: Daftar Tontonan Pengguna
CREATE TABLE daftar_tontonan (
    id_pengguna INT NOT NULL,
    id_anime INT NOT NULL,
    status ENUM('Watching', 'Completed', 'On-Hold', 'Dropped', 'Plan to Watch') NOT NULL,
    skor TINYINT NULL CHECK (skor BETWEEN 1 AND 10),
    episode_ditonton SMALLINT NOT NULL DEFAULT 0 CHECK (episode_ditonton >= 0),
    tanggal_mulai DATE NULL,
    tanggal_selesai DATE NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_pengguna, id_anime),
    CONSTRAINT chk_tanggal_tonton CHECK (tanggal_selesai IS NULL OR tanggal_selesai >= tanggal_mulai),
    CONSTRAINT fk_dt_pengguna FOREIGN KEY (id_pengguna) REFERENCES pengguna(id_pengguna) ON DELETE CASCADE,
    CONSTRAINT fk_dt_anime FOREIGN KEY (id_anime) REFERENCES anime(id_anime) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 8. Tabel Transaksi: Ulasan Pengguna
CREATE TABLE ulasan (
    id_ulasan INT AUTO_INCREMENT PRIMARY KEY,
    id_pengguna INT NOT NULL,
    id_anime INT NOT NULL,
    isi_ulasan TEXT NOT NULL,
    rekomendasi ENUM('Recommended', 'Mixed Feelings', 'Not Recommended') NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_ulasan_user_anime (id_pengguna, id_anime),
    CONSTRAINT fk_ulasan_pengguna FOREIGN KEY (id_pengguna) REFERENCES pengguna(id_pengguna) ON DELETE CASCADE,
    CONSTRAINT fk_ulasan_anime FOREIGN KEY (id_anime) REFERENCES anime(id_anime) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ============================================================================
-- BAGIAN 2: DML — POPULASI 140 BARIS DATA UJI REALISTIS
-- ============================================================================
INSERT INTO genre (nama_genre) VALUES
('Action'), ('Adventure'), ('Comedy'), ('Drama'), ('Fantasy'),
('Mystery'), ('Romance'), ('Sci-Fi'), ('Slice of Life'), ('Suspense');

INSERT INTO studio (nama_studio) VALUES
('Madhouse'), ('Wit Studio'), ('CloverWorks'), ('MAPPA'), ('Ufotable'),
('Kyoto Animation'), ('Bones'), ('A-1 Pictures'), ('Science SARU'), ('CoMix Wave Films');

INSERT INTO pengguna (username, email, created_at) VALUES
('raka_anime', 'raka@example.com', '2025-01-10 08:15:00'),
('nadia_wibu', 'nadia@example.com', '2025-01-12 14:20:00'),
('dimas_otaku', 'dimas@example.com', '2025-02-03 19:45:00'),
('siti_kawaii', 'siti@example.com', '2025-02-18 11:05:00'),
('budi_senpai', 'budi@example.com', '2025-03-01 21:30:00'),
('ayu_chan', 'ayu@example.com', '2025-03-14 09:50:00'),
('farhan_kun', 'farhan@example.com', '2025-04-02 16:10:00'),
('tari_san', 'tari@example.com', '2025-04-19 20:00:00'),
('reza_weeb', 'reza@example.com', '2025-05-05 13:25:00'),
('lina_hikari', 'lina@example.com', '2025-05-22 17:40:00');

INSERT INTO anime (judul, judul_jepang, tipe, jumlah_episode, status_tayang, musim, tahun_tayang) VALUES
('Sousou no Frieren', '葬送のフリーレン', 'TV', 28, 'Finished Airing', 'Fall', 2023),
('Spy x Family', 'SPY×FAMILY', 'TV', 12, 'Finished Airing', 'Spring', 2022),
('Fullmetal Alchemist: Brotherhood', '鋼の錬金術師 FULLMETAL ALCHEMIST', 'TV', 64, 'Finished Airing', 'Spring', 2009),
('Shingeki no Kyojin', '進撃の巨人', 'TV', 25, 'Finished Airing', 'Spring', 2013),
('Kimetsu no Yaiba: Mugen Ressha-hen', '鬼滅の刃 無限列車編', 'Movie', 1, 'Finished Airing', 'Fall', 2020),
('Jujutsu Kaisen 2nd Season', '呪術廻戦 懐玉・玉折／渋谷事変', 'TV', 23, 'Finished Airing', 'Summer', 2023),
('Violet Evergarden', 'ヴァイオレット・エヴァーガーデン', 'TV', 13, 'Finished Airing', 'Winter', 2018),
('Kimi no Na wa.', '君の名は。', 'Movie', 1, 'Finished Airing', 'Summer', 2016),
('Bocchi the Rock!', 'ぼっち・ざ・ろっく！', 'TV', 12, 'Finished Airing', 'Fall', 2022),
('Kaguya-sama wa Kokurasetai', 'かぐや様は告らせたい', 'TV', 12, 'Finished Airing', 'Winter', 2019),
('Dandadan', 'ダンダダン', 'TV', 12, 'Finished Airing', 'Fall', 2024),
('Vinland Saga', 'ヴィンランド・サガ', 'TV', 24, 'Finished Airing', 'Summer', 2019),
('Mob Psycho 100', 'モブサイコ100', 'TV', 12, 'Finished Airing', 'Summer', 2016),
('Kusuriya no Hitorigoto', '薬屋のひとりごと', 'TV', 24, 'Finished Airing', 'Fall', 2023),
('Chainsaw Man', 'チェンソーマン', 'TV', 12, 'Finished Airing', 'Fall', 2022);

INSERT INTO anime_genre (id_anime, id_genre) VALUES
(1, 2), (1, 4), (1, 5),
(2, 1), (2, 3),
(3, 1), (3, 2), (3, 4), (3, 5),
(4, 1), (4, 4), (4, 10),
(5, 1), (5, 5),
(6, 1), (6, 5),
(7, 4), (7, 9),
(8, 4), (8, 7),
(9, 3), (9, 9),
(10, 3), (10, 7),
(11, 1), (11, 3), (11, 8),
(12, 1), (12, 2), (12, 4),
(13, 1), (13, 3), (13, 5),
(14, 4), (14, 6),
(15, 1), (15, 5);

INSERT INTO anime_studio (id_anime, id_studio) VALUES
(1, 1), (2, 2), (2, 3), (3, 7), (4, 2), (5, 5), (6, 4), (7, 6),
(8, 10), (9, 3), (10, 8), (11, 9), (12, 2), (13, 7), (14, 8), (15, 4);

INSERT INTO daftar_tontonan (id_pengguna, id_anime, status, skor, episode_ditonton, tanggal_mulai, tanggal_selesai) VALUES
(1, 1, 'Completed', 10, 28, '2026-01-05', '2026-01-20'),
(1, 2, 'Completed', 8, 12, '2026-01-22', '2026-01-30'),
(1, 3, 'Completed', 10, 64, '2026-02-01', '2026-03-10'),
(1, 6, 'Watching', 9, 15, '2026-04-01', NULL),
(2, 1, 'Completed', 9, 28, '2026-01-10', '2026-02-02'),
(2, 7, 'Completed', 10, 13, '2026-02-05', '2026-02-12'),
(2, 8, 'Completed', 9, 1, '2026-02-14', '2026-02-14'),
(2, 14, 'Watching', 8, 18, '2026-03-15', NULL),
(3, 4, 'Completed', 9, 25, '2026-01-02', '2026-01-18'),
(3, 6, 'Completed', 9, 23, '2026-01-20', '2026-02-05'),
(3, 12, 'Completed', 10, 24, '2026-02-10', '2026-02-28'),
(3, 15, 'Dropped', 6, 4, '2026-03-01', '2026-03-05'),
(4, 2, 'Completed', 9, 12, '2026-01-15', '2026-01-25'),
(4, 9, 'Completed', 10, 12, '2026-02-01', '2026-02-08'),
(4, 10, 'Completed', 9, 12, '2026-02-10', '2026-02-19'),
(5, 3, 'Completed', 10, 64, '2026-01-01', '2026-02-15'),
(5, 5, 'Completed', 8, 1, '2026-02-20', '2026-02-20'),
(5, 13, 'Completed', 9, 12, '2026-03-01', '2026-03-12'),
(6, 1, 'Completed', 10, 28, '2026-02-01', '2026-02-25'),
(6, 8, 'Completed', 9, 1, '2026-03-02', '2026-03-02'),
(6, 11, 'Completed', 8, 12, '2026-03-10', '2026-03-22'),
(7, 4, 'Completed', 9, 25, '2026-02-05', '2026-02-27'),
(7, 12, 'On-Hold', 8, 10, '2026-03-05', NULL),
(7, 15, 'Completed', 8, 12, '2026-03-20', '2026-03-29'),
(8, 7, 'Completed', 9, 13, '2026-01-18', '2026-01-29'),
(8, 10, 'Completed', 9, 12, '2026-02-12', '2026-02-24'),
(8, 14, 'Completed', 9, 24, '2026-03-01', '2026-03-25'),
(9, 1, 'Plan to Watch', NULL, 0, NULL, NULL),
(9, 11, 'Completed', 9, 12, '2026-04-02', '2026-04-14'),
(10, 9, 'Completed', 9, 12, '2026-04-05', '2026-04-15');

INSERT INTO ulasan (id_pengguna, id_anime, isi_ulasan, rekomendasi, created_at) VALUES
(1, 1, 'Perjalanan yang hangat, emosional, dan world-building fantasi yang luar biasa.', 'Recommended', '2026-01-21 10:00:00'),
(1, 3, 'Standar emas anime shounen dengan plot paling solid dari awal hingga tamat.', 'Recommended', '2026-03-11 15:30:00'),
(2, 1, 'Pacing tenang namun setiap episodenya penuh makna mendalam.', 'Recommended', '2026-02-03 09:15:00'),
(2, 7, 'Kualitas animasi Kyoto Animation tiada tanding, sangat menyentuh hati.', 'Recommended', '2026-02-13 20:45:00'),
(3, 4, 'Ketegangan luar biasa sejak episode pertama dan misteri dunia yang memikat.', 'Recommended', '2026-01-19 18:20:00'),
(3, 12, 'Pengembangan karakter Thorfinn adalah salah satu yang terbaik.', 'Recommended', '2026-03-01 12:10:00'),
(3, 15, 'Terlalu brutal dan alurnya kurang cocok dengan selera pribadi saya.', 'Not Recommended', '2026-03-05 22:00:00'),
(4, 9, 'Komedi musik yang sangat relatable bagi introvert dengan visual kreatif.', 'Recommended', '2026-02-09 14:00:00'),
(4, 10, 'Pertarungan psikologis romansa yang kocak dan cerdas.', 'Recommended', '2026-02-20 11:40:00'),
(5, 5, 'Koreografi pertarungan kereta api memukau, meski pacing tengah agak lambat.', 'Mixed Feelings', '2026-02-21 19:00:00'),
(6, 1, 'Musik latar Evan Call membuat petualangan Frieren terasa magis.', 'Recommended', '2026-02-26 16:50:00'),
(6, 11, 'Aksi supernatural cepat dengan animasi nyentrik khas Science SARU.', 'Recommended', '2026-03-23 21:15:00'),
(8, 14, 'Misteri istana kekaisaran yang dikemas apik dengan karakter utama cerdas.', 'Recommended', '2026-03-26 13:30:00'),
(9, 11, 'Sangat menghibur dari awal hingga akhir episode.', 'Recommended', '2026-04-15 08:45:00'),
(10, 9, 'Lagu-lagu Kessoku Band langsung masuk playlist harian saya.', 'Recommended', '2026-04-16 17:20:00');

-- ============================================================================
-- BAGIAN 3: KUERI ANALITIK KOMPLEKS (MULTI-TABLE JOIN, AGREGASI & CTE)
-- ============================================================================
-- 3A. CTE: Peringkat Performa Studio (Minimal 2 ulasan skor & rata-rata >= 8.50)
WITH StatistikStudio AS (
    SELECT 
        s.id_studio,
        s.nama_studio,
        COUNT(DISTINCT ast.id_anime) AS jumlah_karya,
        COUNT(dt.id_pengguna) AS total_penilai,
        ROUND(AVG(dt.skor), 2) AS rata_skor_studio
    FROM studio s
    INNER JOIN anime_studio ast ON s.id_studio = ast.id_studio
    INNER JOIN daftar_tontonan dt ON ast.id_anime = dt.id_anime
    WHERE dt.skor IS NOT NULL
    GROUP BY s.id_studio, s.nama_studio
    HAVING COUNT(dt.id_pengguna) >= 2 AND AVG(dt.skor) >= 8.50
)
SELECT * FROM StatistikStudio
ORDER BY rata_skor_studio DESC;

-- 3B. Subquery: Anime dengan Skor Komunitas di Atas Rata-Rata Global
SELECT 
    a.judul,
    a.tipe,
    COUNT(dt.id_pengguna) AS jumlah_penonton,
    ROUND(AVG(dt.skor), 2) AS skor_komunitas
FROM anime a
INNER JOIN daftar_tontonan dt ON a.id_anime = dt.id_anime
WHERE dt.skor IS NOT NULL
GROUP BY a.id_anime, a.judul, a.tipe
HAVING AVG(dt.skor) > (
    SELECT AVG(skor) FROM daftar_tontonan WHERE skor IS NOT NULL
)
ORDER BY skor_komunitas DESC;

-- ============================================================================
-- BAGIAN 4: VIRTUAL TABLE (2 VIEW WAJIB UNTUK PENYEDERHANAAN LAPORAN)
-- ============================================================================
-- VIEW 1: Katalog Lengkap Anime (Menghitung rata-rata skor & label secara dinamis 3NF)
CREATE OR REPLACE VIEW v_katalog_anime AS
SELECT 
    a.id_anime,
    a.judul,
    a.tipe,
    a.musim,
    a.tahun_tayang,
    GROUP_CONCAT(DISTINCT s.nama_studio SEPARATOR ', ') AS daftar_studio,
    GROUP_CONCAT(DISTINCT g.nama_genre SEPARATOR ', ') AS daftar_genre,
    ROUND(AVG(dt.skor), 2) AS skor_rata_rata,
    CASE 
        WHEN ROUND(AVG(dt.skor)) = 10 THEN 'Masterpiece'
        WHEN ROUND(AVG(dt.skor)) = 9  THEN 'Great'
        WHEN ROUND(AVG(dt.skor)) = 8  THEN 'Very Good'
        WHEN ROUND(AVG(dt.skor)) = 7  THEN 'Good'
        WHEN ROUND(AVG(dt.skor)) >= 5 THEN 'Average'
        WHEN AVG(dt.skor) IS NULL     THEN 'Belum Dinilai'
        ELSE 'Bad'
    END AS label_skor
FROM anime a
LEFT JOIN anime_studio ast ON a.id_anime = ast.id_anime
LEFT JOIN studio s ON ast.id_studio = s.id_studio
LEFT JOIN anime_genre ag ON a.id_anime = ag.id_anime
LEFT JOIN genre g ON ag.id_genre = g.id_genre
LEFT JOIN daftar_tontonan dt ON a.id_anime = dt.id_anime
GROUP BY a.id_anime, a.judul, a.tipe, a.musim, a.tahun_tayang;

-- VIEW 2: Ringkasan Aktivitas & Progres Tontonan Pengguna
CREATE OR REPLACE VIEW v_aktivitas_pengguna AS
SELECT 
    p.username,
    a.judul,
    dt.status,
    CONCAT(dt.episode_ditonton, '/', IFNULL(a.jumlah_episode, '?')) AS progres,
    dt.skor,
    dt.tanggal_selesai
FROM daftar_tontonan dt
INNER JOIN pengguna p ON dt.id_pengguna = p.id_pengguna
INNER JOIN anime a ON dt.id_anime = a.id_anime;

-- Uji Pemanggilan Kedua VIEW:
SELECT * FROM v_katalog_anime ORDER BY skor_rata_rata DESC;
SELECT * FROM v_aktivitas_pengguna LIMIT 10;

-- ============================================================================
-- BAGIAN 5: OPTIMASI PERFORMA (EXPLAIN SEBELUM VS SESUDAH CREATE INDEX)
-- ============================================================================
-- 5A. [BEFORE INDEX] Cek rencana eksekusi sebelum indeks dibuat (type = ALL)
EXPLAIN SELECT id_anime, COUNT(*) AS total_tamat
FROM daftar_tontonan
WHERE tanggal_selesai BETWEEN '2026-01-01' AND '2026-03-31'
GROUP BY id_anime;

-- 5B. Penerapan Composite Index (Leftmost Prefix) & Single Index
CREATE INDEX idx_daftar_selesai_anime ON daftar_tontonan (tanggal_selesai, id_anime);
CREATE INDEX idx_ulasan_created ON ulasan (created_at);

-- 5C. [AFTER INDEX] Cek rencana eksekusi sesudah indeks dibuat (type = range/index)
EXPLAIN SELECT id_anime, COUNT(*) AS total_tamat
FROM daftar_tontonan
WHERE tanggal_selesai BETWEEN '2026-01-01' AND '2026-03-31'
GROUP BY id_anime;

-- 5D. [ANTI-PATTERN DEMO] Contoh kueri salah membungkus kolom dengan fungsi YEAR()
EXPLAIN SELECT id_anime, COUNT(*) AS total_tamat
FROM daftar_tontonan
WHERE YEAR(tanggal_selesai) = 2026
GROUP BY id_anime;

-- ============================================================================
-- BAGIAN 6: KEAMANAN BERBASIS PERAN / DCL (PRINSIP LEAST PRIVILEGE)
-- ============================================================================
CREATE USER 'member_app'@'localhost' IDENTIFIED BY 'MemberMAL2026!';

-- Pemberian hak minimal sesuai peran member aplikasi
GRANT SELECT ON db_animelist.v_katalog_anime TO 'member_app'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON db_animelist.daftar_tontonan TO 'member_app'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON db_animelist.ulasan TO 'member_app'@'localhost';

-- Pencabutan hak destruktif (REVOKE DELETE) agar member tidak bisa menghapus permanen
REVOKE DELETE ON db_animelist.daftar_tontonan FROM 'member_app'@'localhost';
REVOKE DELETE ON db_animelist.ulasan FROM 'member_app'@'localhost';
FLUSH PRIVILEGES;

-- Inspeksi hak akses aktif milik member_app
SHOW GRANTS FOR 'member_app'@'localhost';

/* ----------------------------------------------------------------------------
   [UJI PENOLAKAN DCL MANUAL SAAT LIVE DEMO]
   Buka tab/terminal baru, login sebagai 'member_app' (password: MemberMAL2026!),
   lalu jalankan perintah berikut untuk membuktikan ERROR 1142 (Command Denied):
   
   USE db_animelist;
   SELECT * FROM v_katalog_anime LIMIT 3;          -- HARUS BERHASIL
   DELETE FROM anime WHERE id_anime = 1;           -- GAGAL: ERROR 1142
   DELETE FROM daftar_tontonan WHERE id_anime = 1; -- GAGAL: ERROR 1142
---------------------------------------------------------------------------- */

-- ============================================================================
-- BAGIAN 7: SIMULASI TRANSAKSI ACID (UJI GAGAL ROLLBACK & SUKSES COMMIT)
-- ============================================================================
-- 7A. SKENARIO GAGAL / BATAL (ROLLBACK) — Membuktikan Integritas Data Terjaga
SELECT id_pengguna, id_anime, status, skor, episode_ditonton, tanggal_selesai
FROM daftar_tontonan WHERE id_pengguna = 1 AND id_anime = 6;

START TRANSACTION;
    UPDATE daftar_tontonan
    SET status = 'Completed', skor = 9, episode_ditonton = 23, tanggal_selesai = '2026-04-20'
    WHERE id_pengguna = 1 AND id_anime = 6;
    -- Simulasi terjadi error/pembatalan sebelum ulasan tersimpan -> Batalkan transaksi!
ROLLBACK;

-- Verifikasi pasca-ROLLBACK: Data kembali utuh ke status 'Watching' & tanggal_selesai NULL
SELECT id_pengguna, id_anime, status, skor, episode_ditonton, tanggal_selesai
FROM daftar_tontonan WHERE id_pengguna = 1 AND id_anime = 6;

-- 7B. SKENARIO TRANSAKSI ATOMIK SUKSES (COMMIT) — Update Status + Insert Ulasan
START TRANSACTION;
    UPDATE daftar_tontonan
    SET status = 'Completed', skor = 9, episode_ditonton = 23, tanggal_selesai = '2026-04-20'
    WHERE id_pengguna = 1 AND id_anime = 6;

    INSERT INTO ulasan (id_pengguna, id_anime, isi_ulasan, rekomendasi)
    VALUES (1, 6, 'Arc Shibuya benar-benar intens dengan animasi pertarungan tingkat tinggi.', 'Recommended');
COMMIT;

-- Verifikasi akhir pasca-COMMIT
SELECT * FROM daftar_tontonan WHERE id_pengguna = 1 AND id_anime = 6;
SELECT * FROM ulasan WHERE id_pengguna = 1 AND id_anime = 6;