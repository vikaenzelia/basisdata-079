# Laporan Praktikum Basis Data - Pertemuan 10

**Nama:** Vika Desty Enzelia  
**NPM:** 25430079  
**Kelas:** C  
**Dosen Pengampu:** Dedi Irawan, S.Kom., M.T.I.  
**Tanggal:** 29 November 2026  

## 1. Tujuan Praktikum

Memahami dan mengimplementasikan penggabungan antartabel pada SQL menggunakan `INNER JOIN`, `LEFT JOIN`, penggabungan tiga tabel atau lebih, serta *self join* berdasarkan jalur Entity Relationship Diagram (ERD) pada basis data `kopma_25430079` dan proyek mandiri `akad_25430079`. Mengidentifikasi data tanpa pasangan menggunakan `LEFT JOIN`, memahami perbedaan perilaku fungsi `COUNT(kolom)` dan `COUNT(*)`, serta mencegah terjadinya perkalian Kartesius (*Cartesian product*) akibat syarat klausa `ON` yang tidak lengkap.

## 2. Ringkasan Dasar Teori

Penggabungan tabel (`JOIN`) pada SQL digunakan untuk menggabungkan baris dari dua tabel atau lebih berdasarkan kolom kunci yang saling berelasi antara tabel induk (*primary key*) dan tabel anak (*foreign key*). Jenis `INNER JOIN` hanya menampilkan baris yang memiliki pasangan yang cocok di kedua tabel, sedangkan `LEFT JOIN` mempertahankan seluruh baris dari tabel di sisi kiri meskipun tidak memiliki pasangan pada tabel kanan dengan mengisi kolom tabel kanan sebagai `NULL`.

Saat melakukan penggabungan beberapa tabel sekaligus, kueri harus menelusuri jalur relasi pada ERD secara berurutan agar tidak memutus hubungan antar-entitas atau memicu perkalian Kartesius. Selain itu, setiap kolom kunci yang muncul pada lebih dari satu tabel wajib diawali dengan alias tabel untuk menghindari galat `ERROR 1052 (ambiguous column)`, dan syarat filter untuk tabel kanan pada `LEFT JOIN` perlu diletakkan pada klausa `ON` agar tidak berubah perilaku menjadi `INNER JOIN`.

## 3. Hasil Langkah Percobaan

Pengujian langkah percobaan dilakukan pada basis data `kopma_25430079` dengan mode `ONLY_FULL_GROUP_BY` aktif pada `sql_mode` MariaDB.

1. **D.1 INNER JOIN: Barang Terlaris Oktober (KI-02)**  
   Kueri menelusuri jalur `detail_penjualan` ke `barang` dan `penjualan` dengan penyaringan transaksi bulan Oktober 2026 (`>= '2026-10-01'` dan `< '2026-11-01'`) serta pengelompokan per barang. Hasil pengujian menampilkan empat barang yang masing-masing terjual sebanyak `3` unit, yaitu `ATK-002` (Buku Tulis 58), `ATK-001` (Pulpen Gel 0.5), `MKN-001` (Roti Cokelat), dan `MNM-001` (Air Mineral 600).  
   *(Lampiran tangkapan layar hasil D.1)*

2. **D.2 JOIN Tiga Tabel: Anggota Belanja Terbesar (KI-04)**  
   Kueri menggabungkan tabel `anggota`, `penjualan`, dan `detail_penjualan` menggunakan `COUNT(DISTINCT p.id_penjualan)` untuk menghitung jumlah nota unik serta `SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan)` untuk total belanja. Hasil menampilkan urutan anggota dengan total belanja tertinggi, yaitu `A-0457` (Vika Desty Enzelia, 2 nota, `49500.00`), `A-0458` (Nuti Mistiani, 2 nota, `41500.00`), `A-0459` (Eko Prasetyo, 1 nota, `17000.00`), dan `A-0460` (Dewi Lestari, 1 nota, `12000.00`).  
   *(Lampiran tangkapan layar hasil D.2)*

3. **D.3 LEFT JOIN: Data Tanpa Pasangan**  
   Pengujian `LEFT JOIN` dari `barang` ke `detail_penjualan` dengan `HAVING COUNT(d.id_barang) = 0` menghasilkan `Empty set` karena pada data uji `kopma_25430079` seluruh barang sudah pernah tercatat dalam transaksi penjualan. Saat fungsi diubah menjadi `COUNT(*)` tanpa klausa `HAVING`, kueri menampilkan jumlah kemunculan baris tiap barang pada hasil `LEFT JOIN` (`ATK-001` sebanyak 4 baris, `ATK-002` sebanyak 3 baris, `MNM-001` sebanyak 4 baris, dan `MKN-001` sebanyak 3 baris).  
   *(Lampiran tangkapan layar hasil D.3)*

4. **D.4 Membuktikan Perkalian Kartesius**  
   Menjalankan `SELECT COUNT(*) FROM penjualan, detail_penjualan;` tanpa klausa `ON` menghasilkan `112` baris, yang merupakan hasil perkalian langsung antara 8 baris tabel `penjualan` dan 14 baris tabel `detail_penjualan`. Setelah syarat penggabungan `ON p.id_penjualan = d.id_penjualan` ditambahkan, jumlah baris kembali normal menjadi `14` baris sesuai jumlah rincian transaksi yang valid.  
   *(Lampiran tangkapan layar hasil D.4)*

## 4. Jawaban Titik Analisis

1. **Titik Analisis 1**  
   Informasi yang perlu disampaikan kepada petugas gudang adalah daftar barang dengan tingkat penjualan tinggi (terlaris) namun jumlah stok fisiknya sudah berada di bawah batas minimum (`stok_barang < stok_minimum`), sehingga perlu segera dilakukan pemesanan ulang (*restock*) agar tidak terjadi kekosongan stok saat permintaan tinggi. Kueri gabungan yang diusulkan menelusuri `barang` yang dihubungkan dengan `detail_penjualan` dan `penjualan` dengan syarat stok di bawah batas minimum:
   ```sql
   SELECT b.kode_barang, b.nama_barang, b.stok_barang, b.stok_minimum,
          COALESCE(SUM(d.qty_detail_penjualan), 0) AS terjual_oktober
   FROM barang b
   LEFT JOIN detail_penjualan d ON d.id_barang = b.id_barang
   LEFT JOIN penjualan p ON p.id_penjualan = d.id_penjualan
       AND p.tgl_penjualan >= '2026-10-01' AND p.tgl_penjualan < '2026-11-01'
   WHERE b.stok_barang < b.stok_minimum
   GROUP BY b.id_barang, b.kode_barang, b.nama_barang, b.stok_barang, b.stok_minimum
   ORDER BY terjual_oktober DESC, b.stok_barang ASC;
   ```

2. **Titik Analisis 2**  
   Pada operasi `LEFT JOIN`, baris dari tabel kiri yang tidak memiliki pasangan di tabel kanan tetap dipertahankan dengan mengisi seluruh kolom tabel kanan sebagai `NULL`. Sesuai perilaku fungsi agregat terhadap `NULL`, `COUNT(d.id_barang)` mengabaikan nilai `NULL` sehingga menghasilkan `0` dan lolos penyaringan `HAVING COUNT(d.id_barang) = 0`. Sebaliknya, `COUNT(*)` menghitung jumlah baris yang terbentuk secara keseluruhan (termasuk satu baris hasil `LEFT JOIN` yang kolom kanannya bernilai `NULL`), sehingga nilainya menjadi `1` dan gugur dari syarat `= 0`.

3. **Titik Analisis 3**  
   Cara cepat mendeteksi perkalian Kartesius sebelum menjalankan fungsi agregasi tanpa menghitung secara manual adalah dengan menjalankan `SELECT COUNT(*)` terlebih dahulu pada rancangan kueri `JOIN`, lalu membandingkan hasilnya dengan jumlah baris tabel anak (`SELECT COUNT(*) FROM detail_penjualan`). Jika hasil `COUNT(*)` pada kueri `JOIN` melampaui jumlah baris tabel anak secara tidak wajar, maka terdapat syarat penggabungan `ON` yang terlewat atau relasi *many-to-many* yang belum tepat.

## 5. Hasil Latihan dan Modifikasi

1. **E.1 Daftar Nota Oktober Beserta Kasir dan Anggota**  
   Kueri menggabungkan tabel `penjualan` dengan `petugas` menggunakan `INNER JOIN` dan dengan `anggota` menggunakan `LEFT JOIN`, disertai fungsi `COALESCE(a.nama_anggota, 'Umum')` untuk menangani transaksi non-anggota. Hasil menampilkan tiga transaksi bulan Oktober, yaitu `PJ-2610-0001` (kasir Sari, anggota Vika Desty Enzelia), `PJ-2610-0002` (kasir Rina, pembeli `Umum`), dan `PJ-2610-0003` (kasir Dimas, anggota Nuti Mistiani).  
   *(Lampiran tangkapan layar hasil E.1)*

2. **E.2 Pembuktian AB-04 pada Barang Pulpen Gel 0.5**  
   Kueri menelusuri tabel `detail_penjualan`, `penjualan`, dan `barang` untuk kode barang `ATK-001` (Pulpen Gel 0.5) selama Oktober 2026. Hasil menunjukkan transaksi pada nota `PJ-2610-0003` tanggal `2026-10-18` tercatat dengan `harga_satuan_detail_penjualan` sebesar `4500.00`, berbeda dengan `harga_jual_barang` saat ini pada tabel master `barang` sebesar `4000.00`. Hal ini membuktikan bahwa penyimpanan harga satuan pada tabel detail menjaga keakuratan riwayat transaksi ketika harga master barang berubah.  
   *(Lampiran tangkapan layar hasil E.2)*

## 6. Tugas Mandiri: Milestone Proyek 10

Kueri lintas tabel untuk proyek sistem informasi akademik telah disimpan pada `p10_join_25430079.sql` dan diuji pada basis data `akad_25430079`:

1. **Rekap Jumlah KRS, Mata Kuliah, dan Total SKS per Status (`krs` $\rightarrow$ `detail_krs` $\rightarrow$ `kelas` $\rightarrow$ `mata_kuliah`)**  
   Menggunakan `INNER JOIN` empat tabel dengan agregasi `COUNT(DISTINCT ...)` dan `SUM(...)`, menghasilkan rekap status `disetujui` (2 KRS, 5 mata kuliah, 18 SKS), `draf` (2 KRS, 3 mata kuliah, 10 SKS), dan `ditolak` (1 KRS, 1 mata kuliah, 3 SKS).

2. **Deteksi Mahasiswa Tanpa KRS (`mahasiswa` $\rightarrow$ `krs`)**  
   Menggunakan `LEFT JOIN` dengan penyaringan `HAVING COUNT(k.id_krs) = 0`, menghasilkan `Empty set` karena seluruh data mahasiswa pada basis data uji telah memiliki entri KRS.

3. **Deteksi Mata Kuliah Belum Terdaftar di Detail KRS (`mata_kuliah` $\rightarrow$ `kelas` $\rightarrow$ `detail_krs`)**  
   Menggunakan `LEFT JOIN` berantai dengan kondisi `WHERE d.id_kelas IS NULL`, menghasilkan `Empty set` karena seluruh mata kuliah sudah diambil dalam rincian KRS.

4. **Jumlah Peserta dan Rata-Rata Nilai Tiap Kelas (`kelas` $\rightarrow$ `mata_kuliah` $\rightarrow$ `detail_krs`)**  
   Menggunakan `JOIN` dan `LEFT JOIN` dengan agregasi `COUNT` serta `AVG`, menampilkan lima kelas (`IF-3A` hingga `IF-5B`), termasuk kelas `IF-5B` (Jaringan Komputer) dengan 1 peserta dan `rata_rata_nilai` bernilai `NULL` karena nilai angka belum diinput.

5. **Pasangan Mahasiswa Satu Program Studi (`mahasiswa` $\rightarrow$ `mahasiswa`)**  
   Menggunakan *self join* dengan kondisi `m1.prodi_mahasiswa = m2.prodi_mahasiswa AND m1.id_mahasiswa < m2.id_mahasiswa`, menampilkan tiga pasangan unik mahasiswa program studi `Ilmu Komputer` tanpa duplikasi terbalik.

*(Lampiran tangkapan layar hasil Tugas Mandiri Bagian F)*

## 7. Pembahasan dan Kendala

Pengujian seluruh kueri `JOIN` menunjukkan perbedaan mendasar antara `INNER JOIN` dan `LEFT JOIN` pada data proyek `akad_25430079` maupun `kopma_25430079`. `INNER JOIN` menyaring data hanya pada irisan yang memiliki pasangan valid di seluruh tabel terhubung, sedangkan `LEFT JOIN` mempertahankan seluruh entitas induk di sisi kiri sehingga sangat efektif untuk menemukan data yang belum memiliki transaksi pasangan (seperti pembeli umum pada `penjualan` maupun kelas yang belum memiliki nilai akhir pada `detail_krs`).

Kendala yang ditemui selama praktikum adalah penyesuaian jumlah baris hasil percobaan D.1 dan D.3 pada basis data lokal `kopma_25430079` dibandingkan contoh angka pada buku modul, karena isi data sampel lokal memiliki jumlah baris transaksi yang lebih ringkas, namun struktur logika kueri dan hasil agregasinya tetap berjalan valid sesuai rancangan skema.

## 8. Kesimpulan

Penggabungan tabel menggunakan `JOIN` memungkinkan pengambilan informasi lintas entitas sesuai jalur relasi ERD secara akurat tanpa duplikasi data. Penggunaan `INNER JOIN` tepat diterapkan untuk laporan transaksi yang membutuhkan kecocokan data di seluruh tabel terkait, sedangkan `LEFT JOIN` dibutuhkan untuk mempertahankan data induk yang belum memiliki pasangan serta mendeteksi baris tanpa relasi anak melalui klausa `IS NULL` atau `HAVING COUNT(kolom) = 0`. Selain itu, penulisan alias tabel pada setiap kolom kunci dan pengujian jumlah baris sebelum agregasi terbukti mencegah kesalahan ambiguitas kolom maupun perkalian Kartesius.

## 9. Pernyataan Penggunaan AI

Dalam penyusunan praktikum Pertemuan 10 ini, alat bantu AI digunakan untuk memverifikasi sintaks kueri `JOIN` pada mode ketat `ONLY_FULL_GROUP_BY`, membantu meninjau kesesuaian jalur relasi ERD pada kueri proyek mandiri `akad_25430079`, serta merapikan struktur dokumentasi laporan. Seluruh kueri SQL telah diuji secara langsung pada MariaDB melalui Shell XAMPP dan disesuaikan dengan struktur basis data pribadi.

## 10. Bukti Git

- **Tautan Repositori:** https://github.com/vikaenzelia/basisdata-079
- **Hash Commit:** 45e921c 

## Checklist

[x] Identitas Laporan Lengkap
[x] Tujuan Praktikum Ditulis Ulang
[x] Ringkasan Dasar Teori
[x] Tangkapan Layar / Teks Hasil Percobaan Disertakan
[x] Seluruh Titik Analisis Dijawab Berurutan
[x] Latihan E1 dan E2 Diselesaikan
[x] Milestone Proyek Diselesaikan
[x] Pembahasan dan Kendala Dicatat
[x] Kesimpulan Tersusun
[x] Pernyataan Penggunaan AI Disertakan
[x] Bukti Tautan Git dan Hash Commit Valid