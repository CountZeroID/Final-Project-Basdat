# Panduan Pengambilan Bukti Tangkapan Layar (`bukti/`)

Simpan tangkapan layar (screenshot) hasil eksekusi dari **phpMyAdmin (XAMPP)** atau **MySQL Workbench** ke dalam folder `bukti/` ini sebelum pengumpulan atau demo:

| Nama File Disarankan | Bagian di `db_animelist.sql` / `uji_akses/` | Hal yang Harus Terlihat di Screenshot |
| :--- | :--- | :--- |
| `01_struktur_tabel_8.png` | Bagian 1 (DDL) | Daftar 8 tabel pada database `db_animelist` beserta jumlah baris (20–50 baris per tabel). |
| `02_explain_before_index.png` | Bagian 5A (`EXPLAIN` sebelum `CREATE INDEX`) | Tidak ada indeks kandidat: `possible_keys = NULL`, `key = fk_dt_anime`, `rows` = seluruh baris tabel. |
| `03_explain_after_index.png` | Bagian 5C (`EXPLAIN` sesudah `CREATE INDEX`) | Kolom `key = idx_daftar_selesai_anime`, `type = range`, serta `Extra = Using where; Using index`. |
| `04_explain_antipattern.png` | Bagian 5D (`WHERE YEAR()/MONTH()`) | Menunjukkan fungsi pada kolom berindeks mematikan indeks (`possible_keys = NULL`). |
| `05_dcl_show_grants.png` | Bagian 6 (`SHOW GRANTS`) | Hak akses terpisah untuk `admin_animelist`, `staf_animelist`, dan `analis_animelist`. |
| `06a_dcl_staf_error_1142.png` | `uji_akses/uji_akses_staf.sql` | `SELECT`/`UPDATE` berhasil, lalu `ERROR 1142` saat `DELETE` dan `DROP TABLE`. |
| `06b_dcl_analis_error_1142.png` | `uji_akses/uji_akses_analis.sql` | `SELECT` berhasil, lalu `ERROR 1142` saat `INSERT`/`UPDATE`/`DELETE`. |
| `06c_dcl_admin_akses_penuh.png` | `uji_akses/uji_akses_admin.sql` | `GRANT ALL PRIVILEGES` + `CREATE VIEW` & `DROP VIEW` berhasil. |
| `07a_acid_rollback.png` | Bagian 7A | `UPDATE` + `INSERT` batal bersama saat `ROLLBACK`. |
| `07b_acid_rollback_error.png` | `uji_akses/uji_transaksi_error.sql` | `ERROR 1062` lalu `ROLLBACK`, skor kembali utuh. |
| `08_rollback_otomatis.png` | `uji_akses/uji_rollback_otomatis.sql` | Pesan `ERROR TERTANGKAP -> ROLLBACK OTOMATIS BERHASIL` dan skor tetap 9 (bukan 1). |
| `09_kueri_3a_cte_studio.png` | Bagian 3A (CTE `StatistikStudio`) | Peringkat studio: `nama_studio`, `jumlah_karya`, `total_penilai`, `rata_skor_studio`. |
| `10_kueri_3b_subquery_global.png` | Bagian 3B (Subquery rata-rata global) | Daftar anime dengan `skor_komunitas` di atas rata-rata global. |
