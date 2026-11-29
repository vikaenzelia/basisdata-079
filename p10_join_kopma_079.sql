-- ============================================================================
-- Modul 10: Menghubungkan Tabel dengan JOIN (Kopma)
-- Nama   : Vika Desty Enzelia
-- NPM    : 25430079
-- Kelas  : C
-- ============================================================================

USE kopma_25430079;

SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- ----------------------------------------------------------------------------
-- D.1 INNER JOIN: Barang Terlaris (KI-02)
-- Jalur ERD: barang -> detail_penjualan -> penjualan
-- ----------------------------------------------------------------------------
SELECT
    b.kode_barang,
    b.nama_barang,
    SUM(d.qty_detail_penjualan) AS terjual
FROM detail_penjualan d
JOIN barang b ON b.id_barang = d.id_barang
JOIN penjualan p ON p.id_penjualan = d.id_penjualan
WHERE p.tgl_penjualan >= '2026-10-01' AND p.tgl_penjualan < '2026-11-01'
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
ORDER BY terjual DESC
LIMIT 5;

-- ----------------------------------------------------------------------------
-- D.2 JOIN Tiga Tabel: Anggota Belanja Terbesar (KI-04)
-- Jalur ERD: anggota -> penjualan -> detail_penjualan
-- ----------------------------------------------------------------------------
SELECT
    a.no_anggota,
    a.nama_anggota,
    COUNT(DISTINCT p.id_penjualan) AS nota,
    SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS belanja
FROM anggota a
JOIN penjualan p ON p.id_anggota = a.id_anggota
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
GROUP BY a.id_anggota, a.no_anggota, a.nama_anggota
ORDER BY belanja DESC
LIMIT 5;

-- ----------------------------------------------------------------------------
-- D.3 LEFT JOIN: Data Tanpa Pasangan (COUNT kolom vs COUNT(*))
-- Jalur ERD: barang -> detail_penjualan
-- ----------------------------------------------------------------------------
-- Versi COUNT(d.id_barang) -> barang yang belum pernah terjual bernilai 0
SELECT
    b.kode_barang,
    b.nama_barang,
    COUNT(d.id_barang) AS baris_terjual
FROM barang b
LEFT JOIN detail_penjualan d ON d.id_barang = b.id_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
HAVING COUNT(d.id_barang) = 0;

-- Versi COUNT(*) -> diamati perubahannya untuk Titik Analisis 2
SELECT
    b.kode_barang,
    b.nama_barang,
    COUNT(*) AS baris_terjual_star
FROM barang b
LEFT JOIN detail_penjualan d ON d.id_barang = b.id_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
HAVING COUNT(*) = 0;

-- ----------------------------------------------------------------------------
-- D.4 Membuktikan Perkalian Kartesius
-- Jalur ERD: penjualan -> detail_penjualan
-- ----------------------------------------------------------------------------
-- Tanpa syarat JOIN (perkalian Kartesius: jumlah baris penjualan x detail_penjualan)
SELECT COUNT(*) AS jumlah_baris_kartesius
FROM penjualan, detail_penjualan;

-- Dengan syarat JOIN yang benar
SELECT COUNT(*) AS jumlah_baris_join_valid
FROM penjualan p
JOIN detail_penjualan d ON p.id_penjualan = d.id_penjualan;

-- ----------------------------------------------------------------------------
-- E.1 Nota Oktober beserta Nama Petugas (Kasir) dan Nama Anggota ("Umum" jika NULL)
-- Jalur ERD: penjualan -> petugas; penjualan -> anggota (LEFT JOIN)
-- ----------------------------------------------------------------------------
SELECT
    p.no_nota_penjualan,
    p.tgl_penjualan,
    pt.nama_petugas AS nama_kasir,
    COALESCE(a.nama_anggota, 'Umum') AS nama_anggota
FROM penjualan p
JOIN petugas pt ON pt.id_petugas = p.id_petugas
LEFT JOIN anggota a ON a.id_anggota = p.id_anggota
WHERE p.tgl_penjualan >= '2026-10-01' AND p.tgl_penjualan < '2026-11-01'
ORDER BY p.tgl_penjualan ASC;

-- ----------------------------------------------------------------------------
-- E.2 Pembuktian AB-04: Nota Pulpen Gel 0.5 Sebelum & Sesudah 15 Oktober
-- Jalur ERD: detail_penjualan -> penjualan; detail_penjualan -> barang
-- ----------------------------------------------------------------------------
SELECT
    p.no_nota_penjualan,
    p.tgl_penjualan,
    b.kode_barang,
    b.nama_barang,
    d.harga_satuan_detail_penjualan,
    b.harga_jual_barang,
    CASE
        WHEN p.tgl_penjualan < '2026-10-15' THEN 'Sebelum 15 Oktober'
        ELSE 'Sesudah 15 Oktober'
    END AS periode_transaksi
FROM detail_penjualan d
JOIN penjualan p ON p.id_penjualan = d.id_penjualan
JOIN barang b ON b.id_barang = d.id_barang
WHERE b.kode_barang = 'ATK-001'
  AND p.tgl_penjualan >= '2026-10-01'
  AND p.tgl_penjualan < '2026-11-01'
ORDER BY p.tgl_penjualan ASC;