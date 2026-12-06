# Naskah Pembicara dan Q&A — Proyek Akhir Basis Data (`db_animelist`)

**Proyek:** `db_animelist` — Sistem Katalog & Pelacakan Tontonan Anime  
**Identitas Tim:** `[Nama Kelompok]` | `[Nama Anggota]` | Kelas `[Kelas]`  
**Dosen Pengampu:** `[Nama Dosen]`  
**Target Durasi Bicara:** **9 menit 55 detik** (10 slide, ritme ±130–140 kata/menit, di luar sesi demo & Q&A)

> **Catatan Operasional Demo Aman:**
> - **Jangan** menjalankan `db_animelist.sql` pada basis data utama/produksi karena Bagian 0 memuat `DROP DATABASE IF EXISTS db_animelist` dan `DROP USER IF EXISTS`. Jalankan hanya pada basis data latihan.
> - **Jangan** menampilkan atau membacakan kata sandi akun demo saat presentasi maupun pada tangkapan layar slide.

---

## Ringkasan Alokasi Waktu

| Slide | Topik | Durasi | Perkiraan Kata | Pembicara |
|---:|---|---:|---:|---|
| 1 | Judul dan tujuan | 0:30 | ~65 | `[Anggota 1]` |
| 2 | Masalah dan kebutuhan bisnis | 0:45 | ~100 | `[Anggota 1]` |
| 3 | ERD dan relasi | 1:15 | ~165 | `[Anggota 1 / 2]` |
| 4 | Normalisasi dan integritas | 0:45 | ~100 | `[Anggota 2]` |
| 5 | Data dan kueri analitik | 1:15 | ~165 | `[Anggota 2 / 3]` |
| 6 | VIEW untuk laporan | 0:45 | ~100 | `[Anggota 3]` |
| 7 | Indeks dan EXPLAIN | 1:15 | ~170 | `[Anggota 3 / 4]` |
| 8 | Keamanan akses / RBAC | 0:50 | ~110 | `[Anggota 4]` |
| 9 | Transaksi ACID | 0:55 | ~120 | `[Anggota 4]` |
| 10 | Ringkasan dan tanya jawab | 0:30 | ~65 | `[Seluruh Anggota]` |
| **Total** | | **9:55** | **~1.160** | |

---

## Naskah Per Slide

### Slide 1 — Judul dan Tujuan (`0:30`)

**Gagasan utama:** Memperkenalkan `db_animelist` sebagai penerapan menyeluruh materi Pertemuan 9–14 dalam satu sistem basis data relasional.

**Butir ringkas slide:**
- Proyek: `db_animelist` — Sistem Katalog & Pelacakan Tontonan Anime
- Identitas: `[Nama Kelompok]` · `[Nama Anggota]` · `[Kelas]` · `[Nama Dosen]`
- Cakupan: Skema 3NF (8 tabel), Kueri Analitik, 2 `VIEW`, Indeks & `EXPLAIN`, RBAC, dan Transaksi ACID
- Lingkungan terverifikasi: MariaDB (`InnoDB`, `utf8mb4`)

**Naskah bicara:**
> Selamat pagi/siang `[Nama Dosen]` dan rekan-rekan kelas `[Kelas]`. Kami dari `[Nama Kelompok]`, beranggotakan `[Nama Anggota]`, akan mempresentasikan proyek akhir Basis Data berjudul **`db_animelist`: Sistem Katalog dan Pelacakan Tontonan Anime**. Proyek ini merangkum materi Pertemuan 9 sampai 14—mulai dari perancangan skema ternormalisasi 3NF, penyusunan kueri analitik dan `VIEW`, optimasi indeks dengan `EXPLAIN`, hingga penerapan keamanan peran dan transaksi ACID menggunakan engine `InnoDB`.

---

### Slide 2 — Masalah dan Kebutuhan Bisnis (`0:45`)

**Gagasan utama:** Menjelaskan mengapa pencatatan katalog dan progres tontonan tidak bisa disimpan dalam satu tabel datar.

**Butir ringkas slide:**
- Katalog anime melibatkan banyak genre dan kolaborasi lebih dari satu studio
- Pencatatan satu baris datar memicu *repeating group* dan redundansi data
- Pengguna membutuhkan pelacakan status, progres episode, skor `1–10`, dan ulasan
- Diperlukan aturan integritas unik dan pembatasan hak akses berbasis peran

**Naskah bicara:**
> Masalah utama pada pengelolaan katalog anime adalah hubungan data yang saling terkait. Satu judul anime bisa memiliki beberapa genre sekaligus dan diproduksi oleh lebih dari satu studio. Jika seluruh informasi katalog, genre, studio, dan aktivitas pengguna digabung dalam satu tabel, akan muncul *repeating group*, redundansi data, serta risiko inkonsistensi saat pembaruan. Karena itu, sistem kami harus memenuhi empat kebutuhan bisnis: menjaga keunikan akun pengguna dan judul anime per tahun tayang, memisahkan relasi banyak-ke-banyak secara rapi, mencatat progres tontonan serta maksimal satu ulasan per pengguna per anime, dan membatasi siapa yang boleh mengubah atau menghapus data.

---

### Slide 3 — ERD dan Relasi (`1:15`)

**Gagasan utama:** Menunjukkan pemetaan 3 level perancangan (Konseptual, Logikal, Fisikal) menjadi 8 tabel berelasi dengan PK/FK.

**Butir ringkas slide:**
- 8 tabel dalam `snake_case` (`InnoDB`, `utf8mb4`), melampaui syarat minimal 5 tabel
- Master referensi: `genre`, `studio` · Entitas utama: `pengguna`, `anime`
- *Junction table* M:N: `anime_genre`, `anime_studio` (*Composite PK*)
- Tabel transaksi: `daftar_tontonan` (*Composite PK*) dan `ulasan` (`UNIQUE (id_pengguna, id_anime)`)

**Naskah bicara:**
> Pada berkas ERD kami, perancangan disusun bertahap dari level konseptual notasi Chen, level logikal normalisasi, hingga level fisikal Crow's Foot yang diimplementasikan menjadi delapan tabel—melebihi batas minimal lima tabel pada instruksi tugas. Seluruh tabel menggunakan penamaan `snake_case` dengan primary key `INT AUTO_INCREMENT` pada tabel master dan entitas utama.
>
> Ada dua tabel master referensi, yaitu `genre` dan `studio`, serta dua entitas utama, yaitu `pengguna` dan `anime`. Karena relasi antara `anime` dengan `genre` dan `anime` dengan `studio` bersifat *many-to-many*, keduanya dipecah menggunakan dua *junction table*: `anime_genre` dan `anime_studio` dengan *Composite Primary Key*.
>
> Untuk aktivitas pengguna, `daftar_tontonan` menghubungkan `pengguna` dan `anime` lewat *Composite PK* `(id_pengguna, id_anime)` sehingga satu pengguna hanya memiliki satu baris progres per judul. Sementara itu, tabel `ulasan` memakai kunci `id_ulasan` ditambah `UNIQUE KEY (id_pengguna, id_anime)` agar satu pengguna maksimal menulis satu ulasan untuk setiap anime.

---

### Slide 4 — Normalisasi dan Integritas (`0:45`)

**Gagasan utama:** Membuktikan skema bebas anomali hingga 3NF dan ditegakkan oleh *constraint* DDL.

**Butir ringkas slide:**
- **1NF:** Hapus *repeating group* (genre & studio dipisah menjadi nilai atomik)
- **2NF:** Hapus ketergantungan parsial lewat tabel master dan *junction table*
- **3NF:** Hapus ketergantungan transitif; rata-rata skor & label kualitas dihitung dinamis di `VIEW`
- **Integritas:** `UNIQUE`, `CHECK` (`skor 1–10`, `jumlah_episode > 0`, `tanggal_selesai >= tanggal_mulai`), `ON DELETE RESTRICT` vs `CASCADE`

**Naskah bicara:**
> Proses normalisasi membawa skema dari *Unnormalized Form* ke 3NF. Pada 1NF, daftar genre dan studio yang sebelumnya berupa *repeating group* dipisah agar setiap sel bernilai atomik. Pada 2NF, ketergantungan parsial dihilangkan dengan memisahkan atribut master ke tabel masing-masing dan memindahkan relasi M:N ke *junction table*. Pada 3NF, kami menghindari ketergantungan transitif dengan tidak menyimpan kolom turunan seperti rata-rata skor maupun label kualitas pada tabel `anime`; keduanya dihitung dinamis melalui `VIEW`.
>
> Integritas referensial dan aturan bisnis ditegakkan langsung di DDL: `CHECK` untuk batas skor `1–10`, episode, dan urutan tanggal, `UNIQUE` untuk identitas akun dan kombinasi `(judul, tahun_tayang)`, `ON DELETE RESTRICT` untuk melindungi data master yang masih dipakai transaksi, serta `ON DELETE CASCADE` saat akun pengguna dihapus.

---

### Slide 5 — Data Uji dan Kueri Analitik (`1:15`)

**Gagasan utama:** Menunjukkan populasi data uji realistis dan dua kueri analitik kompleks (CTE dan subquery) untuk menjawab pertanyaan bisnis.

**Butir ringkas slide:**
- Data uji realistis 20–50 baris per tabel: **233 baris** pada DML awal (**234 baris** di `01_struktur_tabel_8.png` setelah `COMMIT` Bagian 7B menambah 1 ulasan)
- **Kueri 3A (CTE `StatistikStudio`):** `INNER JOIN` 3 tabel (`studio`, `anime_studio`, `daftar_tontonan`), `GROUP BY`, `HAVING COUNT >= 2 AND AVG >= 8.50`
- **Kueri 3B (Scalar Subquery):** `INNER JOIN` `anime` dan `daftar_tontonan`, membandingkan rata-rata skor anime terhadap rata-rata global
- *Catatan bukti:* Output aktual Bagian 3A & 3B belum ada di folder `bukti/` — jalankan saat demo / isi `[hasil aktual eksekusi]`

**Naskah bicara:**
> Untuk pengujian, setiap tabel diisi 20 hingga 50 baris data realistis—bukan data asal-asalan. Total awal pada bagian DML adalah 233 baris, dan pada tangkapan layar verifikasi jumlah baris tercatat 234 baris karena transaksi `COMMIT` di bagian akhir menambahkan satu ulasan baru pada tabel `ulasan`.
>
> Di atas data tersebut, kami menyusun dua kueri analitik utama yang memanfaatkan `INNER JOIN`, agregasi, serta filter `WHERE` sebelum `GROUP BY` dan `HAVING` setelah agregasi. Kueri pertama memakai CTE bernama `StatistikStudio` yang menggabungkan `studio`, `anime_studio`, dan `daftar_tontonan` untuk mencari studio dengan minimal dua penilai dan rata-rata skor sekurang-kurangnya 8,50. Penggunaan CTE membuat ringkasan metrik mudah dibaca sebelum diurutkan.
>
> Kueri kedua menggunakan *scalar subquery* di klausa `HAVING` untuk menyaring anime yang skor rata-rata komunitasnya melampaui rata-rata skor global seluruh entri bernilai. Karena tangkapan layar output kueri 3A dan 3B belum kami sertakan di slide, hasil aktualnya akan kami jalankan langsung pada sesi demo *[atau: dapat dilihat pada hasil eksekusi aktual di samping jika sudah ditempelkan]*.

---

### Slide 6 — VIEW untuk Laporan (`0:45`)

**Gagasan utama:** Menyederhanakan pelaporan berulang dan menjaga konsistensi rumus melalui dua *Tabel Virtual*.

**Butir ringkas slide:**
- `v_katalog_anime`: 5 `LEFT JOIN` (6 tabel), `GROUP_CONCAT` studio & genre, `ROUND(AVG(dt.skor), 2)`, dan `CASE` `label_skor`
- `v_aktivitas_pengguna`: `INNER JOIN` 3 tabel, format progres `CONCAT(episode_ditonton, '/', jumlah_episode)`
- Kedua `VIEW` terbukti berjalan pada tangkapan layar `06_dcl_error_1142.png`
- Tidak menduplikasi data fisik; laporan selalu mengikuti tabel sumber

**Naskah bicara:**
> Untuk memenuhi syarat minimal dua `VIEW`, kami membangun dua *tabel virtual* agar pelaporan tidak perlu menulis ulang kueri `JOIN` panjang setiap saat. Pertama, `v_katalog_anime` menggabungkan enam tabel memakai `LEFT JOIN`, merangkum daftar studio dan genre dengan `GROUP_CONCAT`, lalu menghitung `skor_rata_rata` dan `label_skor` secara dinamis—memastikan konsistensi rumus 3NF tanpa menyimpan angka turunan secara fisik.
>
> Kedua, `v_aktivitas_pengguna` menggabungkan `daftar_tontonan`, `pengguna`, dan `anime` untuk menampilkan status tontonan dan progres episode dalam format ringkas seperti `28/28`. Pada tangkapan layar pengujian, kedua `VIEW` ini terbukti mengembalikan data aktual dengan benar, misalnya *Fullmetal Alchemist: Brotherhood* dengan skor `10.00` hingga *Sousou no Frieren* `9.67` pada `v_katalog_anime`, sekaligus menjadi lapisan baca yang aman bagi peran analis.

---

### Slide 7 — Indeks dan Analisis `EXPLAIN` (`1:15`)

**Gagasan utama:** Membaca bukti rencana eksekusi `EXPLAIN` secara jujur (sebelum indeks, sesudah indeks, anti-pattern) beserta keterbatasannya.

**Butir ringkas slide:**
- Indeks komposit `idx_daftar_selesai_anime (tanggal_selesai, id_anime)` (*Leftmost Prefix*)
- **Sebelum (`02`):** `type = index`, `possible_keys = NULL`, `key = fk_dt_anime`, **`rows = 42`**
- **Sesudah (`03`):** `type = range`, `key = idx_daftar_selesai_anime`, **`rows = 12`**, `Extra = Using where; Using index; Using temporary; Using filesort`
- **Anti-pattern (`04`):** `YEAR()/MONTH()` mematikan indeks (`possible_keys = NULL`, kembali `rows = 42`)
- **Keterbatasan & tinjauan:** Menggunakan `EXPLAIN` (bukan `EXPLAIN ANALYZE`) pada 42 baris — tidak mengklaim peningkatan waktu; `idx_anime_judul` perlu ditinjau karena `uk_judul_tahun` sudah diawali `judul`

**Naskah bicara:**
> Untuk optimasi, kami membuat indeks komposit `idx_daftar_selesai_anime` dengan urutan `(tanggal_selesai, id_anime)` mengikuti aturan *Leftmost Prefix*, karena kueri target menyaring rentang `tanggal_selesai` pada Maret 2026 lalu mengelompokkan berdasarkan `id_anime`.
>
> Dari tangkapan layar `EXPLAIN` aktual di MariaDB, sebelum indeks dibuat tidak ada indeks kandidat untuk tanggal (`possible_keys = NULL`); optimizer memilih pemindaian penuh indeks foreign key `fk_dt_anime` dengan `type = index` dan memeriksa seluruh **42 baris**. Setelah indeks komposit dibuat, rencana berubah menjadi `type = range` menggunakan `idx_daftar_selesai_anime`, estimasi baris turun dari **42 menjadi 12**, dan `Using index` menunjukkan data terbaca langsung dari indeks. Catatannya, muncul `Using temporary; Using filesort` karena pengelompokan `id_anime` dilakukan sesudah filter rentang tanggal.
>
> Kami juga menguji anti-pattern fungsi `YEAR()` dan `MONTH()` pada kolom berindeks; hasilnya indeks kembali mati (`possible_keys = NULL`) dan pemindaian kembali ke 42 baris. Sebagai keterbatasan, pengujian memakai `EXPLAIN`—bukan `EXPLAIN ANALYZE`—pada tabel 42 baris, sehingga kami tidak mengklaim angka percepatan milidetik. Selain itu, indeks tambahan `idx_anime_judul` layak ditinjau karena `uk_judul_tahun` sudah diawali kolom `judul`.

---

### Slide 8 — Keamanan Akses / RBAC (`0:50`)

**Gagasan utama:** Menerapkan prinsip *Least Privilege* melalui pemisahan 3 akun peran `@localhost` tanpa akun `root`.

**Butir ringkas slide:**
- Tiga akun `@localhost` (tanpa `root`, tanpa host `'%'`): `admin_animelist`, `staf_animelist`, `analis_animelist`
- **Admin:** `ALL PRIVILEGES` pada `db_animelist.*`
- **Staf:** Kelola katalog & progres, namun `REVOKE DELETE` pada `daftar_tontonan` dan `ulasan` serta `SELECT` saja pada `pengguna`
- **Analis:** `SELECT` (*Read-Only*) pada `db_animelist.*`
- **Bukti:** `SHOW GRANTS` (`05`) dan `ERROR 1142` saat staf mencoba `DELETE`/`DROP` (`06`); uji tolak `analis` disiapkan saat demo

**Naskah bicara:**
> Pada aspek keamanan DCL, aplikasi tidak menggunakan akun `root` dan seluruh akun dibatasi hanya untuk host `localhost`. Kami membagi akses ke tiga peran sesuai prinsip *Least Privilege*. Pertama, `admin_animelist` memegang hak penuh pada `db_animelist.*` untuk pemeliharaan skema. Kedua, `staf_animelist` dapat mengelola katalog dan memperbarui progres tontonan, tetapi hak `DELETE` pada `daftar_tontonan` dan `ulasan` kami cabut melalui `REVOKE DELETE` agar riwayat transaksi tidak bisa dihapus permanen. Ketiga, `analis_animelist` hanya memiliki izin `SELECT` bersifat *read-only* untuk kebutuhan pelaporan.
>
> Tangkapan layar `SHOW GRANTS` mengonfirmasi susunan hak akses tersebut, dan uji coba dengan akun staf menghasilkan `ERROR 1142` saat mencoba `DELETE` transaksi maupun `DROP TABLE`. Pada demo nanti, kami juga dapat menunjukkan penolakan `INSERT`/`UPDATE`/`DELETE` bagi akun analis.

---

### Slide 9 — Transaksi ACID (`0:55`)

**Gagasan utama:** Menjamin sifat *Atomicity* (*All or Nothing*) saat memperbarui progres tontonan dan menyimpan ulasan dalam satu transaksi `InnoDB`.

**Butir ringkas slide:**
- Satu rangkaian bisnis: `UPDATE daftar_tontonan` + `INSERT ulasan` di dalam `START TRANSACTION`
- **Skenario Gagal (`07a`):** `UPDATE skor = 3` + `INSERT ulasan` pada `(2, 8)` → `ROLLBACK` membatalkan keduanya (`skor` kembali `9`, `jml_ulasan = 0`)
- **Skenario Error Nyata (`07b`):** `UPDATE skor = 2` diikuti `INSERT` duplikat `(1, 6)` → memicu `ERROR 1062` (`uk_ulasan_user_anime`), `ROLLBACK` memulihkan `skor = 9`
- **Skenario Sukses (Bagian 7B):** `COMMIT` menyimpan pembaruan progres dan ulasan `(1, 6)` secara permanen (terkonfirmasi `ulasan = 26` dan status `Completed`)

**Naskah bicara:**
> Transaksi ACID kami terapkan pada alur penyelesaian tontonan sekaligus penulisan ulasan, karena keduanya harus berhasil bersama atau batal bersama—prinsip *All or Nothing* untuk mencegah transaksi setengah jalan. Seluruh tabel menggunakan engine `InnoDB` yang mendukung transaksi.
>
> Pada skenario pembatalan (`07a`), transaksi mengubah skor menjadi `3` dan menyisipkan satu ulasan untuk pasangan `(2, 8)`, lalu dijalankan `ROLLBACK`. Hasil verifikasi membuktikan skor kembali `9` dan jumlah ulasan tetap `0`.
>
> Pada skenario kesalahan nyata (`07b`), transaksi mengubah skor pasangan `(1, 6)` menjadi `2`, kemudian `INSERT` ulasan gagal karena melanggar `UNIQUE KEY uk_ulasan_user_anime` dengan pesan `ERROR 1062`. Setelah `ROLLBACK`, skor kembali utuh menjadi `9`. Sebaliknya, pada skenario sukses Bagian 7B, `COMMIT` mengesahkan pembaruan status `Completed` dan penambahan ulasan secara permanen.

---

### Slide 10 — Ringkasan, Alur Demo, dan Tanya Jawab (`0:30`)

**Gagasan utama:** Menutup presentasi secara ringkas, mengarahkan transisi ke demo langsung, dan membuka sesi tanya jawab.

**Butir ringkas slide:**
- Empat pilar rubrik terpenuhi: 8 tabel 3NF, kueri CTE/subquery & 2 `VIEW`, indeks + `EXPLAIN`, serta RBAC + ACID
- Alur demo singkat (di basis data latihan): ERD/struktur tabel → kueri CTE & `VIEW` → `EXPLAIN` → `ERROR 1142` → `ROLLBACK`
- Terima kasih — **Sesi Tanya Jawab**

**Naskah bicara:**
> Sebagai penutup, `db_animelist` menghubungkan perancangan skema 3NF delapan tabel dengan kueri analitik, dua `VIEW`, optimasi indeks terverifikasi `EXPLAIN`, pemisahan peran DCL, dan transaksi ACID yang menjaga integritas data. Berikutnya kami siap mendemonstrasikan langsung di basis data latihan mulai dari struktur ERD, hasil kueri analitik, perbandingan `EXPLAIN`, uji penolakan akses, hingga skenario `ROLLBACK`. Terima kasih atas perhatian `[Nama Dosen]` dan rekan-rekan; kami persilakan bila ada pertanyaan.

---

## 5 Pertanyaan yang Mungkin Diajukan Dosen & Jawaban Singkat

### 1. Mengapa `genre` dan `studio` dipisah ke *junction table*, dan di mana bukti penerapan 3NF pada proyek ini?
**Jawaban singkat:**  
Satu anime dapat memiliki banyak genre dan diproduksi lebih dari satu studio (kolaborasi), sementara satu genre atau studio juga dimiliki banyak anime—sehingga relasinya *many-to-many*. Memisahkannya ke `anime_genre` dan `anime_studio` menghilangkan *repeating group* (1NF) dan ketergantungan parsial (2NF). Untuk 3NF, selain memisahkan data master `pengguna`, `anime`, `genre`, dan `studio` ke tabel masing-masing, atribut turunan seperti `skor_rata_rata` dan `label_skor` tidak disimpan sebagai kolom fisik di tabel `anime`, melainkan dihitung dinamis melalui `v_katalog_anime` agar bebas ketergantungan transitif dan tidak terjadi inkonsistensi saat skor berubah.

### 2. Pada screenshot `EXPLAIN` sesudah indeks (`03`), mengapa masih muncul `Using temporary; Using filesort`, dan apakah indeks `idx_anime_judul` benar-benar diperlukan?
**Jawaban singkat:**  
Indeks komposit kami berurutan `(tanggal_selesai, id_anime)` mengikuti aturan *Leftmost Prefix* agar filter rentang `WHERE tanggal_selesai BETWEEN ...` dapat memakai `type = range` dan memangkas estimasi baris dari 42 menjadi 12 sekaligus menjadi *covering index* (`Using index`). Karena urutan daun indeks diurutkan menurut `tanggal_selesai` terlebih dahulu—bukan `id_anime`—MariaDB tetap memakai `Using temporary; Using filesort` untuk mengelompokkan `GROUP BY id_anime` atas 12 baris tersaring tersebut. Terkait `idx_anime_judul`, kami mencatat bahwa `anime` sudah memiliki `UNIQUE KEY uk_judul_tahun (judul, tahun_tayang)` yang diawali kolom `judul`; sehingga `idx_anime_judul` berpotensi redundan dan dapat dihapus setelah diverifikasi tidak dibutuhkan untuk pola kueri khusus.

### 3. Mengapa tidak menampilkan angka percepatan waktu (misalnya dari ratusan milidetik menjadi di bawah 1 ms)?
**Jawaban singkat:**  
Ada dua alasan metodologis. Pertama, kueri yang kami jalankan adalah `EXPLAIN`, yang menampilkan estimasi rencana eksekusi optimizer—bukan `EXPLAIN ANALYZE` (atau `ANALYZE SELECT` di MariaDB) yang mengukur waktu eksekusi aktual. Kedua, tabel `daftar_tontonan` berisi 42 baris sesuai rentang data uji tugas (20–50 baris per tabel). Pada dataset sekecil itu, waktu eksekusi sudah mendekati nol bahkan sebelum indeks dan belum merepresentasikan beban ratusan ribu baris; karena itu bukti yang jujur adalah perubahan rencana eksekusi (`type: index → range`, `key: idx_daftar_selesai_anime`, `rows: 42 → 12`) dan bukti "Indeks Mati" pada anti-pattern `YEAR()/MONTH()`.

### 4. Mengapa hak akses `staf_animelist` hanya dicabut `DELETE` pada tabel transaksi, sedangkan `analis_animelist` dibuat *read-only*, dan mengapa tidak memakai akun `root`?
**Jawaban singkat:**  
Sesuai prinsip *Least Privilege* dan *Defense in Depth* di Pertemuan 13, akun `root` tidak boleh dipakai aplikasi karena kompromi satu titik akan membuka akses penuh ke seluruh server. `staf_animelist` perlu memperbarui katalog dan progres tontonan, tetapi `REVOKE DELETE` pada `daftar_tontonan` dan `ulasan` mencegah penghapusan riwayat transaksi secara permanen (`ERROR 1142`), sementara `pengguna` dibatasi `SELECT` saja. Sebaliknya, `analis_animelist` hanya bertugas membaca laporan dan `VIEW`, sehingga cukup diberi `SELECT` pada `db_animelist.*` agar tidak ada risiko perubahan data tak sengaja.

### 5. Bagaimana proyek membuktikan sifat *Atomicity* pada transaksi ACID, dan apa yang terjadi jika tidak memakai engine `InnoDB`?
**Jawaban singkat:**  
Pembaruan status/skor pada `daftar_tontonan` dan penambahan baris pada `ulasan` dibungkus dalam satu blok `START TRANSACTION`. Bukti `07a` menunjukkan `ROLLBACK` membatalkan `UPDATE` dan `INSERT` sekaligus, sedangkan bukti `07b` menunjukkan ketika `INSERT` ulasan gagal karena duplikasi kunci (`ERROR 1062` pada `uk_ulasan_user_anime`), `ROLLBACK` mengembalikan skor `daftar_tontonan` dari `2` ke nilai awal `9` sehingga tidak terjadi transaksi setengah jalan. Seluruh tabel memakai `ENGINE=InnoDB` karena engine non-transaksional (seperti `MyISAM`) mengabaikan `ROLLBACK` dan tidak dapat membatalkan `UPDATE` yang telanjur dijalankan.

---

## Sumber Rujukan

- Instruksi Proyek Akhir: `Optimasi Kueri, Indexing  Proyek Akhir.pdf` (hlm. 15–21)
- Materi Kuliah Basis Data Pertemuan 9–14: `D:\basdat-2\9\9.tex` s.d. `D:\basdat-2\14\14.tex`
- Berkas Proyek Lokal (`Final-Project-Basdat-main`): `README.md`, `db_animelist.sql`, `erd_db_animelist_2.drawio`, `uji_akses/*.sql`, `bukti/README.md`, dan `bukti/01` s.d. `bukti/07b`
