-- ============================================================================
-- Modul 10: Menghubungkan Tabel dengan JOIN (Tugas Mandiri Proyek)
-- Nama   : Vika Desty Enzelia
-- NPM    : 25430079
-- Kelas  : C
-- ============================================================================

USE akad_25430079;

SET SESSION sql_mode = CONCAT(@@sql_mode, ', ONLY_FULL_GROUP_BY');

-- ----------------------------------------------------------------------------
-- 1. [INNER JOIN 3 Tabel + Agregasi] Rekap pengambilan MK & SKS per status KRS
-- Jalur ERD: krs -> detail_krs -> kelas -> mata_kuliah
-- ----------------------------------------------------------------------------
SELECT
    k.status_krs,
    COUNT(DISTINCT k.id_krs) AS jumlah_krs,
    COUNT(d.id_kelas) AS jumlah_mk,
    SUM(mk.sks_mata_kuliah) AS total_sks
FROM krs k
JOIN detail_krs d ON d.id_krs = k.id_krs
JOIN kelas kl ON kl.id_kelas = d.id_kelas
JOIN mata_kuliah mk ON mk.id_mata_kuliah = kl.id_mata_kuliah
GROUP BY k.status_krs
ORDER BY total_sks DESC;

-- ----------------------------------------------------------------------------
-- 2. [LEFT JOIN Data Tanpa Pasangan] Mahasiswa yang belum pernah mengambil KRS
-- Jalur ERD: mahasiswa -> krs
-- ----------------------------------------------------------------------------
SELECT
    m.nim_mahasiswa,
    m.nama_mahasiswa,
    m.prodi_mahasiswa,
    COUNT(k.id_krs) AS jumlah_krs
FROM mahasiswa m
LEFT JOIN krs k ON k.id_mahasiswa = m.id_mahasiswa
GROUP BY m.id_mahasiswa, m.nim_mahasiswa, m.nama_mahasiswa, m.prodi_mahasiswa
HAVING COUNT(k.id_krs) = 0;

-- ----------------------------------------------------------------------------
-- 3. [LEFT JOIN Data Tanpa Pasangan] Mata kuliah yang belum pernah diambil di detail_krs
-- Jalur ERD: mata_kuliah -> kelas -> detail_krs
-- ----------------------------------------------------------------------------
SELECT
    mk.kode_mata_kuliah,
    mk.nama_mata_kuliah,
    mk.sks_mata_kuliah
FROM mata_kuliah mk
LEFT JOIN kelas kl ON kl.id_mata_kuliah = mk.id_mata_kuliah
LEFT JOIN detail_krs d ON d.id_kelas = kl.id_kelas
WHERE d.id_kelas IS NULL;

-- ----------------------------------------------------------------------------
-- 4. [JOIN + Agregasi] Rata-rata nilai & jumlah peserta tiap kelas (termasuk yang belum ada nilai)
-- Jalur ERD: kelas -> mata_kuliah; kelas -> detail_krs
-- ----------------------------------------------------------------------------
SELECT
    kl.kode_kelas,
    mk.nama_mata_kuliah,
    kl.hari_kelas,
    COUNT(d.id_krs) AS jumlah_peserta,
    ROUND(AVG(d.nilai_angka_detail_krs), 2) AS rata_rata_nilai
FROM kelas kl
JOIN mata_kuliah mk ON mk.id_mata_kuliah = kl.id_mata_kuliah
LEFT JOIN detail_krs d ON d.id_kelas = kl.id_kelas
GROUP BY kl.id_kelas, kl.kode_kelas, mk.nama_mata_kuliah, kl.hari_kelas
ORDER BY kl.kode_kelas ASC;

-- ----------------------------------------------------------------------------
-- 5. [Self Join] Pasangan mahasiswa dari program studi yang sama
-- Jalur ERD: mahasiswa (m1) -> mahasiswa (m2) [self-join berdasarkan prodi_mahasiswa]
-- ----------------------------------------------------------------------------
SELECT
    m1.nim_mahasiswa AS nim_1,
    m1.nama_mahasiswa AS mahasiswa_1,
    m2.nim_mahasiswa AS nim_2,
    m2.nama_mahasiswa AS mahasiswa_2,
    m1.prodi_mahasiswa
FROM mahasiswa m1
JOIN mahasiswa m2
    ON m1.prodi_mahasiswa = m2.prodi_mahasiswa
   AND m1.id_mahasiswa < m2.id_mahasiswa
ORDER BY m1.prodi_mahasiswa, m1.id_mahasiswa, m2.id_mahasiswa;