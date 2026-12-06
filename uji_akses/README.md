# Panduan Langkah-Langkah Uji Akses (DCL/RBAC) & Transaksi ACID (`uji_akses/`)

Folder ini berisi 5 skrip SQL terpisah untuk menguji pembatasan hak akses berbasis peran (*Role-Based Access Control* / DCL) dan penanganan error transaksi ACID (`ERROR 1062` + `ROLLBACK`) pada basis data **`db_animelist`**.

---

## Ringkasan Skrip Pengujian

| No | Nama Berkas | Akun yang Digunakan | Tujuan Pengujian | Hasil yang Diharapkan |
|---:|---|---|---|---|
| 1 | [`uji_akses_admin.sql`](uji_akses_admin.sql) | `admin_animelist@localhost` | Membuktikan hak penuh pada `db_animelist.*` (DML & DDL) | Seluruh perintah `SELECT`, `CREATE VIEW`, dan `DROP VIEW` **berhasil** |
| 2 | [`uji_akses_staf.sql`](uji_akses_staf.sql) | `staf_animelist@localhost` | Membuktikan hak baca/ubah operasional serta pembatasan `REVOKE DELETE` & tanpa DDL | `SELECT` & `UPDATE` **berhasil**; `DELETE` (`daftar_tontonan`, `ulasan`) & `DROP TABLE` **gagal (`ERROR 1142`)** |
| 3 | [`uji_akses_analis.sql`](uji_akses_analis.sql) | `analis_animelist@localhost` | Membuktikan peran pelaporan bersifat *Read-Only* | `SELECT` pada `VIEW` & agregasi **berhasil**; `INSERT`, `UPDATE`, `DELETE` **gagal (`ERROR 1142`)** |
| 4 | [`uji_transaksi_error.sql`](uji_transaksi_error.sql) | `admin_animelist@localhost` | Demo interaktif `ERROR 1062` (*Duplicate Key*) diikuti `ROLLBACK` manual | `INSERT` duplikat `(1, 6)` memicu **`ERROR 1062`**; pasca-`ROLLBACK`, `skor` kembali **`9`** |
| 5 | [`uji_rollback_otomatis.sql`](uji_rollback_otomatis.sql) | `admin_animelist@localhost` | Simulasi `ROLLBACK` otomatis lewat *stored procedure* (`SQLEXCEPTION` handler) | Tampil pesan `ERROR TERTANGKAP -> ROLLBACK OTOMATIS BERHASIL`; `skor` tetap **`9`** |

---

## Prasyarat Sebelum Memulai

1. **Aktifkan server MySQL / MariaDB** (misalnya melalui **XAMPP Control Panel** → klik **Start** pada modul **MySQL**).
2. **Jalankan skrip utama [`../db_animelist.sql`](../db_animelist.sql) terlebih dahulu di basis data latihan.**
   > **Peringatan:** Bagian 0 pada `db_animelist.sql` menjalankan `DROP DATABASE IF EXISTS db_animelist` dan `DROP USER IF EXISTS`. Jalankan hanya pada lingkungan latihan/lokal.
   - Eksekusi penuh skrip utama akan membuat 3 akun peran `@localhost`, mengisi data uji, dan menjalankan `COMMIT` Bagian 7B sehingga pasangan `(id_pengguna=1, id_anime=6)` sudah berstatus `Completed` (`skor = 9`) dan memiliki 1 ulasan — kondisi ini menjadi prasyarat untuk Langkah 4 dan Langkah 5.
3. **Buka terminal CLI MySQL/MariaDB (disarankan untuk live demo):**
   - Pada XAMPP Windows, buka **Command Prompt / PowerShell**, lalu arahkan ke binari MySQL atau direktori proyek:
     ```powershell
     cd C:\xampp\mysql\bin
     ```
   - Gunakan opsi `-p` **tanpa mengetik password langsung di baris perintah** agar kata sandi tersembunyi saat presentasi (nilai kata sandi akun latihan tercatat pada komentar header tiap berkas `.sql` dan Bagian 6 [`../db_animelist.sql`](../db_animelist.sql)):
     ```powershell
     .\mysql.exe -u <nama_akun> -p db_animelist
     ```

---

## Langkah 1 — Uji Akses Admin Database (`uji_akses_admin.sql`)

**Tujuan:** Membuktikan akun `admin_animelist@localhost` dapat membaca data, memanggil `VIEW`, serta menjalankan perintah DDL pada `db_animelist.*`.

1. Login ke MariaDB/MySQL sebagai `admin_animelist`:
   ```powershell
   mysql -u admin_animelist -p db_animelist
   ```
2. Jalankan skrip pengujian (dari direktori root proyek, atau ganti dengan path lengkap berkas):
   ```sql
   SOURCE uji_akses/uji_akses_admin.sql;
   ```
   *(Alternatif: buka file [`uji_akses_admin.sql`](uji_akses_admin.sql) di **MySQL Workbench** atau tab **SQL** **phpMyAdmin** setelah login sebagai `admin_animelist`, lalu jalankan seluruhnya.)*
3. **Verifikasi hasil:**
   - `SHOW GRANTS FOR CURRENT_USER();` menampilkan `GRANT ALL PRIVILEGES ON db_animelist.*`.
   - `SELECT COUNT(*) AS total_anime FROM anime;` dan `SELECT * FROM v_katalog_anime LIMIT 5;` menampilkan hasil tanpa error.
   - Pembuatan dan penghapusan view uji (`CREATE OR REPLACE VIEW v_uji_admin ...` → `SELECT` → `DROP VIEW v_uji_admin;`) berjalan tuntas.

---

## Langkah 2 — Uji Akses Staf Operasional (`uji_akses_staf.sql`)

**Tujuan:** Membuktikan `staf_animelist@localhost` dapat membaca dan memperbarui progres, tetapi ditolak saat mencoba `DELETE` pada tabel transaksi maupun `DROP TABLE`.

1. Keluar dari sesi sebelumnya (`exit;`), lalu login sebagai `staf_animelist`:
   ```powershell
   mysql -u staf_animelist -p db_animelist
   ```
2. Jalankan perintah pada [`uji_akses_staf.sql`](uji_akses_staf.sql) **secara bertahap** agar setiap penolakan `ERROR 1142` terlihat jelas:
   - **Langkah 2a — Cek hak akses & operasi yang diizinkan (harus berhasil):**
     ```sql
     SHOW GRANTS FOR CURRENT_USER();
     SELECT * FROM v_aktivitas_pengguna LIMIT 5;
     UPDATE daftar_tontonan
     SET episode_ditonton = episode_ditonton
     WHERE id_pengguna = 1 AND id_anime = 1;
     ```
   - **Langkah 2b — Uji perintah terlarang (wajib gagal `ERROR 1142`):**
     ```sql
     DELETE FROM daftar_tontonan WHERE id_pengguna = 1 AND id_anime = 1;
     DELETE FROM ulasan WHERE id_pengguna = 1 AND id_anime = 1;
     DROP TABLE ulasan;
     ```
3. **Verifikasi hasil:**
   - `SHOW GRANTS` tidak lagi mencantumkan izin `DELETE` pada `daftar_tontonan` dan `ulasan`.
   - Ketiga perintah pada Langkah 2b menghasilkan **`ERROR 1142 (42000): DELETE/DROP command denied to user 'staf_animelist'@'localhost'`**.

---

## Langkah 3 — Uji Akses Analitik / Reporting (`uji_akses_analis.sql`)

**Tujuan:** Membuktikan `analis_animelist@localhost` bersifat *Read-Only* (hanya `SELECT`).

1. Keluar dari sesi sebelumnya (`exit;`), lalu login sebagai `analis_animelist`:
   ```powershell
   mysql -u analis_animelist -p db_animelist
   ```
2. Jalankan perintah pada [`uji_akses_analis.sql`](uji_akses_analis.sql) **secara bertahap**:
   - **Langkah 3a — Cek hak akses & kueri laporan (harus berhasil):**
     ```sql
     SHOW GRANTS FOR CURRENT_USER();
     SELECT * FROM v_katalog_anime ORDER BY skor_rata_rata DESC LIMIT 10;
     SELECT status, COUNT(*) AS jumlah FROM daftar_tontonan GROUP BY status;
     ```
   - **Langkah 3b — Uji modifikasi data (wajib gagal `ERROR 1142`):**
     ```sql
     INSERT INTO genre (nama_genre) VALUES ('Test_Gagal');
     UPDATE daftar_tontonan SET skor = 1 WHERE id_pengguna = 1 AND id_anime = 1;
     DELETE FROM anime WHERE id_anime = 1;
     ```
3. **Verifikasi hasil:**
   - `SHOW GRANTS` hanya menampilkan `GRANT SELECT ON db_animelist.*`.
   - Seluruh perintah pada Langkah 3b ditolak dengan **`ERROR 1142 (42000)`** (`INSERT`/`UPDATE`/`DELETE command denied`).

---

## Langkah 4 — Simulasi Interaktif `ERROR 1062` + `ROLLBACK` (`uji_transaksi_error.sql`)

**Tujuan:** Membuktikan sifat *Atomicity* (*All or Nothing*) saat `UPDATE` berhasil sementara namun `INSERT` gagal melanggar `UNIQUE KEY`, lalu `ROLLBACK` memulihkan data ke kondisi awal.

> **Catatan sesi transaksi:** Jalankan pengujian ini di **CLI `mysql`** atau **MySQL Workbench** agar seluruh perintah berada dalam **satu koneksi aktif**. Pada phpMyAdmin, setiap klik *Go* di tab SQL memakai koneksi HTTP terpisah sehingga transaksi interaktif dapat berakhir otomatis.

1. Login sebagai `admin_animelist`:
   ```powershell
   mysql -u admin_animelist -p db_animelist
   ```
2. **Cek kondisi awal** pasangan `(1, 6)`:
   ```sql
   SELECT id_pengguna, id_anime, status, skor
   FROM daftar_tontonan
   WHERE id_pengguna = 1 AND id_anime = 6;
   ```
   Pastikan tampil `status = Completed` dan **`skor = 9`**.
3. **Mulai transaksi dan ubah skor sementara:**
   ```sql
   START TRANSACTION;

   UPDATE daftar_tontonan
   SET skor = 2
   WHERE id_pengguna = 1 AND id_anime = 6;
   ```
   Akan tampil `Query OK, 1 row affected` (perubahan belum di-`COMMIT`).
4. **Picu error duplikasi `UNIQUE KEY`:**
   ```sql
   INSERT INTO ulasan (id_pengguna, id_anime, isi_ulasan, rekomendasi)
   VALUES (1, 6, 'Ulasan duplikat pemicu ERROR 1062 saat live demo.', 'Not Recommended');
   ```
   DBMS menolak dengan **`ERROR 1062 (23000): Duplicate entry '1-6' for key 'uk_ulasan_user_anime'`**.
5. **Batalkan transaksi dengan `ROLLBACK`:**
   ```sql
   ROLLBACK;
   ```
6. **Verifikasi pasca-`ROLLBACK`:**
   ```sql
   SELECT id_pengguna, id_anime, status, skor
   FROM daftar_tontonan
   WHERE id_pengguna = 1 AND id_anime = 6;
   ```
   **Hasil:** `skor` kembali utuh menjadi **`9`** (tidak berubah menjadi `2`).

---

## Langkah 5 — Simulasi `ROLLBACK` Otomatis via *Stored Procedure* (`uji_rollback_otomatis.sql`)

**Tujuan:** Menunjukkan penanganan error otomatis menggunakan `DECLARE EXIT HANDLER FOR SQLEXCEPTION` yang langsung mengeksekusi `ROLLBACK` saat `ERROR 1062` terjadi.

> **Penting (phpMyAdmin):** Skrip ini memakai `DELIMITER $$`. **Jangan menempelkan isinya langsung ke kotak tab SQL phpMyAdmin** karena dapat memicu `#2014 Commands out of sync`. Gunakan salah satu metode di bawah ini.

1. **Opsi A — Melalui CLI MariaDB/MySQL (login sebagai `admin_animelist` dari direktori root proyek):**
   ```sql
   SOURCE uji_akses/uji_rollback_otomatis.sql;
   ```
2. **Opsi B — Melalui tab Import phpMyAdmin:**
   - Login ke phpMyAdmin sebagai `admin_animelist` (atau `root` di lingkungan lokal latihan).
   - Pilih database **`db_animelist`** → buka tab **Import**.
   - Pilih berkas `uji_akses/uji_rollback_otomatis.sql` → klik **Import / Go**.
3. **Opsi C — Melalui MySQL Workbench:**
   - Buka [`uji_rollback_otomatis.sql`](uji_rollback_otomatis.sql), lalu jalankan seluruh skrip sekaligus (*Execute entire script*).
4. **Verifikasi hasil:**
   - Muncul hasil `ERROR TERTANGKAP -> ROLLBACK OTOMATIS BERHASIL (UPDATE skor dibatalkan)`.
   - Kueri verifikasi menampilkan `skor` pasangan `(1, 6)` tetap **`9`** (bukan `1`) dan `jumlah_ulasan_1_6` tetap **`1`**.
   - Prosedur sementara `sp_simulasi_rollback_error` otomatis dihapus kembali pada baris terakhir skrip.

---

## Pemecahan Masalah Singkat

- **`ERROR 1062` tidak muncul pada Langkah 4 atau Langkah 5:** pastikan skrip utama [`../db_animelist.sql`](../db_animelist.sql) telah dijalankan tuntas hingga Bagian 7B (`COMMIT` ulasan `(1, 6)`).
- **`Access denied for user ...`:** pastikan Bagian 6 pada `db_animelist.sql` sudah dijalankan dan Anda login dari `localhost`.
- **Ingin mengulang demo dari kondisi bersih:** jalankan ulang [`../db_animelist.sql`](../db_animelist.sql) pada database latihan untuk mereset seluruh tabel, data uji, indeks, dan akun peran.
- **Referensi tangkapan layar bukti:** lihat daftar lengkap pada [`../bukti/README.md`](../bukti/README.md).
