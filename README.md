# `db_animelist` — Sistem Katalog & Pelacakan Tontonan Anime

Proyek Akhir Mata Kuliah **Basis Data I** (Pertemuan 9–14) yang mengimplementasikan perancangan dan pengelolaan basis data relasional menggunakan **MySQL / MariaDB** (`InnoDB`, `utf8mb4`, normalisasi **3NF**).

---

## Fitur & Materi yang Diimplementasikan

Seluruh skrip utama berada pada [`db_animelist.sql`](db_animelist.sql) dan disusun agar aman dijalankan ulang (*idempotent*):

1. **Reset Lingkungan (Bagian 0)**
   - Menghapus database `db_animelist` dan user uji `member_app` jika sudah ada sebelumnya.
2. **DDL & Normalisasi 3NF — 8 Tabel Relasional (Bagian 1)**
   - Menggunakan engine `InnoDB`, `CHECK` constraint, `UNIQUE KEY`, serta `FOREIGN KEY` dengan aksi `ON DELETE CASCADE` dan `ON DELETE RESTRICT`.
3. **DML — 142 Baris Data Uji Realistis (Bagian 2)**
   - Mengisi data master (`genre`, `studio`, `pengguna`, `anime`), tabel relasi M:N (`anime_genre`, `anime_studio`), serta data transaksi (`daftar_tontonan`, `ulasan`).
4. **Kueri Analitik Kompleks (Bagian 3)**
   - **CTE (`WITH StatistikStudio`)**: Peringkat performa studio dengan minimal 2 penilai dan rata-rata skor $\ge 8.50$.
   - **Subquery**: Menampilkan anime dengan skor komunitas di atas rata-rata global.
5. **Virtual Table / Views (Bagian 4)**
   - `v_katalog_anime`: Katalog lengkap anime beserta daftar studio, genre, rata-rata skor, dan label kualitas (`Masterpiece` hingga `Bad`).
   - `v_aktivitas_pengguna`: Ringkasan status tontonan, progres episode, skor, dan tanggal selesai per pengguna.
6. **Optimasi Performa & Indexing (Bagian 5)**
   - Perbandingan `EXPLAIN` sebelum dan sesudah pembuatan *composite index* (`idx_daftar_selesai_anime`) dan *single index* (`idx_ulasan_created`).
   - Demonstrasi *anti-pattern* kueri menggunakan fungsi `YEAR()` pada kolom terindeks.
7. **Keamanan Berbasis Peran / DCL (Bagian 6)**
   - Penerapan prinsip *Least Privilege* untuk akun `'member_app'@'localhost'` (`GRANT` terbatas + `REVOKE DELETE` pada `daftar_tontonan` dan `ulasan`).
8. **Simulasi Transaksi ACID (Bagian 7)**
   - Skenario gagal (`START TRANSACTION` $\rightarrow$ `ROLLBACK`) untuk menjaga integritas data.
   - Skenario atomik sukses (`START TRANSACTION` $\rightarrow$ `UPDATE` + `INSERT` $\rightarrow$ `COMMIT`).

---

## Struktur Tabel (8 Tabel — 3NF)

| Kategori | Nama Tabel | Deskripsi |
| :--- | :--- | :--- |
| Master Referensi | `genre` | Daftar genre anime (`Action`, `Fantasy`, dll.) |
| Master Referensi | `studio` | Daftar studio animasi (`Madhouse`, `MAPPA`, dll.) |
| Entitas Utama | `pengguna` | Data akun pengguna terdaftar |
| Entitas Utama | `anime` | Data katalog anime (judul, tipe, episode, musim, tahun) |
| Junction (M:N) | `anime_genre` | Relasi *many-to-many* antara `anime` dan `genre` |
| Junction (M:N) | `anime_studio` | Relasi *many-to-many* antara `anime` dan `studio` |
| Transaksi | `daftar_tontonan` | Status tontonan, progres episode, dan skor (1–10) per pengguna |
| Transaksi | `ulasan` | Ulasan teks dan status rekomendasi pengguna terhadap anime |

### Entity Relationship Diagram (ERD)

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

## Cara Menjalankan

### Prasyarat
- **MySQL 8.0+** atau **MariaDB 10.4+** (disarankan MySQL 8.0+ karena menggunakan CTE `WITH` dan `CHECK` constraint).
- Klien database seperti MySQL Workbench, DBeaver, phpMyAdmin, atau ekstensi SQL di VS Code.

### Langkah Eksekusi
1. Buka aplikasi klien MySQL (misalnya **MySQL Workbench** atau **DBeaver**) dan hubungkan ke server MySQL lokal dengan akun `root` atau akun yang memiliki hak `CREATE DATABASE` & `CREATE USER`.
2. Buka file [`db_animelist.sql`](db_animelist.sql).
3. Jalankan seluruh skrip (*Execute All*).
4. Untuk menguji pembatasan hak akses **DCL (Bagian 6)** secara manual, buat koneksi baru menggunakan kredensial uji lokal berikut:
   - **Username:** `member_app`
   - **Host:** `localhost`
   - **Password:** `MemberMAL2026!` *(hanya untuk pengujian lokal)*
   Lalu coba jalankan kueri `SELECT` pada `v_katalog_anime` (berhasil) dan `DELETE` pada `anime` / `daftar_tontonan` (ditolak dengan `ERROR 1142`).
