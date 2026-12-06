# Panduan Pengambilan Bukti Tangkapan Layar (`bukti/`)

Simpan tangkapan layar (screenshot) hasil eksekusi dari **phpMyAdmin (XAMPP)** atau **MySQL Workbench** ke dalam folder `bukti/` ini sebelum pengumpulan atau demo:

| Nama File Disarankan | Bagian di `db_animelist.sql` / `uji_akses/` | Hal yang Harus Terlihat di Screenshot |
| :--- | :--- | :--- |
| `01_struktur_tabel_8.png` | Bagian 1 (DDL) | Daftar 8 tabel pada database `db_animelist` beserta jumlah baris (20–50 baris per tabel). |
| `02_explain_before_index.png` | Bagian 5A (`EXPLAIN` sebelum `CREATE INDEX`) | Kolom `type = ALL` dan `key = NULL` (Full Table Scan). |
| `03_explain_after_index.png` | Bagian 5C (`EXPLAIN` sesudah `CREATE INDEX`) | Kolom `key = idx_daftar_selesai_anime`, `type = range`/`index`, serta `Extra = Using where; Using index`. |
| `04_explain_antipattern.png` | Bagian 5D (`WHERE YEAR(tanggal_selesai) = 2026 ...`) | Menunjukkan fungsi pada kolom berindeks menggagalkan pencarian `range` index. |
| `05_dcl_show_grants.png` | Bagian 6 (`SHOW GRANTS`) | Hak akses terpisah untuk `admin_animelist`, `staf_animelist`, dan `analis_animelist`. |
| `06_dcl_error_1142.png` | `uji_akses/uji_akses_staf.sql` & `uji_akses_analis.sql` | Pesan `ERROR 1142 (42000): DELETE command denied` saat staf/analis mencoba menghapus atau mengubah data terlarang. |
| `07_acid_rollback_error.png` | Bagian 7A–7B & `uji_akses/uji_transaksi_error.sql` | Bukti `UPDATE` + `INSERT` batal bersama saat `ROLLBACK`, serta skor kembali utuh setelah `ERROR 1062`. |
| `08_rollback_otomatis.png` | `uji_akses/uji_rollback_otomatis.sql` | Pesan `ERROR TERTANGKAP -> ROLLBACK OTOMATIS BERHASIL` dan skor tetap 9 (bukan 1). |
