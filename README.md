# `db_animelist` — Sistem Katalog & Pelacakan Tontonan Anime

Proyek Akhir Mata Kuliah **Basis Data I** (Pertemuan 9–14) yang mengimplementasikan perancangan dan pengelolaan basis data relasional menggunakan **MySQL 8.0+ / MariaDB 10.4+ (XAMPP)** (`InnoDB`, `utf8mb4`, normalisasi **3NF**).

**Tautan Cepat:**
- [Skrip SQL Utama (`db_animelist.sql`)](db_animelist.sql)
- [Panduan Langkah-Langkah Uji Akses & Transaksi (`uji_akses/README.md`)](uji_akses/README.md) · [Folder Uji Akses (`uji_akses/`)](uji_akses/)
- [Presentasi Akhir Basis Data (`outputs/Presentasi-Akhir-Basis-Data-db_animelist.pptx`)](outputs/Presentasi-Akhir-Basis-Data-db_animelist.pptx)
- [Laporan Proyek Akhir Word (`outputs/Laporan-Proyek-Akhir-Basis-Data-db_animelist.docx`)](outputs/Laporan-Proyek-Akhir-Basis-Data-db_animelist.docx)
- [Panduan Bukti Tangkapan Layar (`bukti/README.md`)](bukti/README.md)

---

## 1. Analisis Kebutuhan Bisnis & Aturan (*Business Rules*)

### 1.1 Latar Belakang & Tujuan

Komunitas penonton anime membutuhkan sistem terpusat untuk mengelola katalog anime beserta informasi studio dan genre-nya, sekaligus mencatat riwayat progres tontonan, skor penilaian, dan ulasan pengguna secara akurat tanpa duplikasi data maupun anomali transaksi.

### 1.2 Aktor & Pemisahan Peran (RBAC — Tanpa `root`)

| Peran | Akun Database | Tanggung Jawab & Batasan Hak Akses |
| :--- | :--- | :--- |
| **Admin Database** | `admin_animelist` | Mengelola struktur tabel, indeks, view, serta pemeliharaan penuh `db_animelist.*`. |
| **Staf Operasional** | `staf_animelist` | Mengelola katalog anime (`INSERT`/`UPDATE`/`DELETE` master katalog) dan memperbarui aktivitas tontonan, namun **dilarang menghapus permanen** data `daftar_tontonan`, `ulasan`, maupun `pengguna` (`REVOKE DELETE`). |
| **Analitik / Reporting** | `analis_animelist` | Akses **Read-Only** (`SELECT`) terhadap view dan tabel laporan untuk statistik studio, skor komunitas, dan progres pengguna tanpa hak ubah/hapus. |

### 1.3 Aturan Bisnis (*Business Rules*)

1. **Keunikan Identitas Pengguna:** Setiap pengguna wajib memiliki `username` dan `email` yang unik.
2. **Keunikan Katalog Anime:** Kombinasi `(judul, tahun_tayang)` bersifat unik (`uk_judul_tahun`) untuk mencegah duplikasi judul yang sama pada tahun rilis yang sama, sementara `jumlah_episode` harus bernilai positif (`CHECK > 0`).
3. **Klasifikasi Multi-Nilai (M:N):** Satu anime dapat memiliki banyak genre dan diproduksi oleh satu atau lebih studio (kolaborasi studio), sehingga dipisahkan ke tabel *junction* `anime_genre` dan `anime_studio`.
4. **Pelacakan Tontonan & Validasi:** Setiap pengguna hanya memiliki satu catatan progres per anime pada `daftar_tontonan` (*Composite PK* `(id_pengguna, id_anime)`). Nilai `skor` dibatasi `1–10`, `episode_ditonton >= 0`, dan `tanggal_selesai >= tanggal_mulai` (`chk_tanggal_tonton`).
5. **Satu Ulasan per Pengguna per Anime:** Pengguna maksimal menulis satu ulasan untuk satu judul anime (`UNIQUE KEY uk_ulasan_user_anime`).
6. **Integritas Referensial (`RESTRICT` vs `CASCADE`):**
   - Data master (`anime`, `genre`, `studio`) yang masih direferensikan oleh data transaksi dilindungi dengan `ON DELETE RESTRICT`.
   - Jika akun `pengguna` dihapus, seluruh entri milik pengguna pada `daftar_tontonan` dan `ulasan` ikut terhapus otomatis (`ON DELETE CASCADE`).
7. **Atomisitas Pembaruan & Ulasan:** Pembaruan status selesai menonton (`UPDATE daftar_tontonan`) dan penyimpanan ulasan (`INSERT ulasan`) berjalan dalam satu transaksi ACID agar keduanya sukses bersama (`COMMIT`) atau batal bersama (`ROLLBACK`).

---

## 2. Proses Normalisasi (1NF $\rightarrow$ 2NF $\rightarrow$ 3NF)

1. **Unnormalized Form (UNF) $\rightarrow$ 1NF:** Menghilangkan atribut berulang (*repeating groups*) seperti daftar genre dan daftar studio yang dipisahkan koma menjadi baris atomik.
2. **1NF $\rightarrow$ 2NF:** Menghilangkan ketergantungan parsial (*partial dependency*) dengan memisahkan relasi *many-to-many* ke tabel *junction* `anime_genre` dan `anime_studio` serta memisahkan data master `anime`, `genre`, `studio`, dan `pengguna`.
3. **2NF $\rightarrow$ 3NF:** Menghilangkan ketergantungan transitif (*transitive dependency*). Atribut turunan seperti **rata-rata skor anime** dan **label kualitas** (`Masterpiece`, `Great`, dll.) tidak disimpan sebagai kolom fisik pada tabel `anime`, melainkan dihitung dinamis melalui *View* `v_katalog_anime`.

---

## 3. Struktur Tabel (8 Tabel — 20 s.d. 50 Baris Data Uji per Tabel)

| Kategori | Nama Tabel | Jumlah Baris | Deskripsi |
| :--- | :--- | :---: | :--- |
| Master Referensi | `genre` | 20 | Daftar genre anime (`Action`, `Fantasy`, `Seinen`, dll.) |
| Master Referensi | `studio` | 20 | Daftar studio animasi (`Madhouse`, `MAPPA`, `Ufotable`, dll.) |
| Entitas Utama | `pengguna` | 25 | Data akun pengguna terdaftar |
| Entitas Utama | `anime` | 25 | Data katalog anime (judul, tipe, episode, musim, tahun) |
| Junction (M:N) | `anime_genre` | 50 | Relasi *many-to-many* antara `anime` dan `genre` |
| Junction (M:N) | `anime_studio` | 26 | Relasi *many-to-many* antara `anime` dan `studio` |
| Transaksi | `daftar_tontonan` | 42 | Status tontonan, progres episode, dan skor (`1–10`) per pengguna |
| Transaksi | `ulasan` | 25 | Ulasan teks dan status rekomendasi pengguna terhadap anime |

### Entity Relationship Diagram (ERD)

> File diagram sumber juga tersedia pada [`erd_db_animelist_2.drawio`](erd_db_animelist_2.drawio).

```mermaid
erDiagram
    pengguna ||--o{ daftar_tontonan : memiliki
    anime ||--o{ daftar_tontonan : dicatat_dalam
    pengguna ||--o{ ulasan : menulis
    anime ||--o{ ulasan : menerima
    anime ||--o{ anime_genre : memiliki
    genre ||--o{ anime_genre : dikategorikan
    anime ||--o{ anime_studio : diproduksi
    studio ||--o{ anime_studio : memproduksi

    pengguna {
        int id_pengguna PK
        varchar username UK
        varchar email UK
        datetime created_at
    }
    anime {
        int id_anime PK
        varchar judul
        varchar judul_jepang
        enum tipe
        smallint jumlah_episode
        enum status_tayang
        enum musim
        smallint tahun_tayang
    }
    genre {
        int id_genre PK
        varchar nama_genre UK
    }
    studio {
        int id_studio PK
        varchar nama_studio UK
    }
    daftar_tontonan {
        int id_pengguna PK,FK
        int id_anime PK,FK
        enum status
        tinyint skor
        smallint episode_ditonton
        date tanggal_mulai
        date tanggal_selesai
        datetime created_at
    }
    ulasan {
        int id_ulasan PK
        int id_pengguna FK
        int id_anime FK
        text isi_ulasan
        enum rekomendasi
        datetime created_at
    }
```

---

## 4. Fitur & Komponen SQL Utama ([`db_animelist.sql`](db_animelist.sql))

| Bagian | Materi Pertemuan | Implementasi |
| :--- | :--- | :--- |
| **Bagian 0–1** | DDL & Integritas | Reset lingkungan aman (*idempotent*) + 8 tabel 3NF (`InnoDB`, `CHECK`, `UNIQUE`, `FK`). |
| **Bagian 2** | DML | Populasi 233 baris total data uji realistis (20–50 baris di setiap tabel). |
| **Bagian 3** | Kueri Analitik | **CTE** `StatistikStudio` (performa studio rata-rata $\ge 8.50$) & **Subquery** anime di atas rata-rata global. |
| **Bagian 4** | Virtual Table | `v_katalog_anime` (agregasi studio, genre, skor, label) & `v_aktivitas_pengguna` (progres episode). |
| **Bagian 5** | Indexing & `EXPLAIN` | *Composite Index* `(tanggal_selesai, id_anime)` + *Single Index* `created_at` & `judul`; uji `EXPLAIN` sebelum vs sesudah indeks serta *anti-pattern* `YEAR()/MONTH()`. |
| **Bagian 6** | Keamanan / DCL | 3 akun peran terpisah (`admin_animelist`, `staf_animelist`, `analis_animelist`) dengan `GRANT`, `REVOKE DELETE`, dan `SHOW GRANTS`. |
| **Bagian 7** | Transaksi ACID | **7A:** `ROLLBACK` membatalkan `UPDATE` + `INSERT` sekaligus. **7B:** `COMMIT` menyukseskan `UPDATE` + `INSERT` secara atomik. **7C:** Uji `ERROR 1062` + `ROLLBACK` (dipisah ke `uji_akses/` agar skrip utama tetap aman diimpor langsung). |

---

## 5. Cara Menjalankan & Pengujian

### 5.1 Eksekusi Skrip Utama

1. Jalankan server **MySQL / MariaDB** (misalnya melalui **XAMPP Control Panel** $\rightarrow$ `Start` pada **MySQL**).
2. Buka **phpMyAdmin** (`http://localhost/phpmyadmin`) atau **MySQL Workbench**.
3. Impor atau jalankan seluruh isi [`db_animelist.sql`](db_animelist.sql). Skrip akan berjalan tuntas tanpa error.

### 5.2 Pengujian Peran DCL & Error Transaksi

> **Panduan lengkap langkah demi langkah** (prasyarat, perintah login CLI/phpMyAdmin/MySQL Workbench, urutan eksekusi, verifikasi hasil, serta pemecahan masalah) tersedia pada **[`uji_akses/README.md`](uji_akses/README.md)**.

Daftar skrip pengujian terpisah di folder [`uji_akses/`](uji_akses/):

- [`uji_akses/uji_akses_admin.sql`](uji_akses/uji_akses_admin.sql) — Login sebagai `admin_animelist` (Password: `AdminAnime2026!`).
- [`uji_akses/uji_akses_staf.sql`](uji_akses/uji_akses_staf.sql) — Login sebagai `staf_animelist` (Password: `StafAnime2026!`), membuktikan `UPDATE` berhasil & `DELETE` pada tabel transaksi gagal (`ERROR 1142`).
- [`uji_akses/uji_akses_analis.sql`](uji_akses/uji_akses_analis.sql) — Login sebagai `analis_animelist` (Password: `AnalisAnime2026!`), membuktikan `SELECT` berhasil & `INSERT`/`UPDATE`/`DELETE` gagal (`ERROR 1142`).
- [`uji_akses/uji_transaksi_error.sql`](uji_akses/uji_transaksi_error.sql) — Demo interaktif `ERROR 1062` + `ROLLBACK` langsung saat presentasi.
- [`uji_akses/uji_rollback_otomatis.sql`](uji_akses/uji_rollback_otomatis.sql) — Versi *stored procedure*: `ROLLBACK` otomatis saat `ERROR 1062` lewat `SQLEXCEPTION` handler.

> **Catatan impor phpMyAdmin:** [db_animelist.sql](db_animelist.sql) sengaja dibuat tanpa `DELIMITER` / `CREATE PROCEDURE` supaya bisa diimpor sekaligus tanpa error `#2014 Commands out of sync`. Untuk [uji_rollback_otomatis.sql](uji_akses/uji_rollback_otomatis.sql), gunakan tab **Import** phpMyAdmin atau jalankan lewat MySQL Workbench, jangan ditempel ke kotak query phpMyAdmin.

### 5.3 Bukti Tangkapan Layar (`bukti/`)

Lihat panduan lengkap daftar screenshot `EXPLAIN`, `SHOW GRANTS`, `ERROR 1142`, dan `ROLLBACK` pada [`bukti/README.md`](bukti/README.md).

### 5.4 Dokumentasi Presentasi, Laporan, & Audit (`outputs/`)

- [`outputs/Presentasi-Akhir-Basis-Data-db_animelist.pptx`](outputs/Presentasi-Akhir-Basis-Data-db_animelist.pptx) — Slide presentasi 10 halaman (16:9, tema *Paper & Ink*) lengkap dengan diagram ERD dan *speaker notes*.
- [`outputs/Laporan-Proyek-Akhir-Basis-Data-db_animelist.docx`](outputs/Laporan-Proyek-Akhir-Basis-Data-db_animelist.docx) — Laporan lengkap proyek akhir dalam format Word.
- [`outputs/Naskah-Pembicara-dan-QA.docx`](outputs/Naskah-Pembicara-dan-QA.docx) & [`outputs/Naskah-Pembicara-dan-QA.md`](outputs/Naskah-Pembicara-dan-QA.md) — Naskah pembicara 10 slide (durasi 9:55) dan 5 Q&A dosen.
- [`outputs/Laporan-Audit-Kepatuhan.md`](outputs/Laporan-Audit-Kepatuhan.md) — Laporan pencocokan artefak proyek terhadap instruksi tugas dan rubrik penilaian.
