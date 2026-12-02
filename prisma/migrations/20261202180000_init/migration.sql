-- CreateTable
CREATE TABLE `tb_dokumen` (
    `id_dokumen` INTEGER NOT NULL AUTO_INCREMENT,
    `id_siswa` INTEGER NULL,
    `jenis_dokumen` ENUM('kk', 'akta', 'ijazah', 'pas_foto', 'kio / kks / pip / pkh') NULL,
    `file_path` VARCHAR(255) NULL,
    `uploaded_at` TIMESTAMP(0) NOT NULL DEFAULT CURRENT_TIMESTAMP(0),

    INDEX `id_siswa`(`id_siswa`),
    PRIMARY KEY (`id_dokumen`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `tb_orang_tua` (
    `id_ortu` INTEGER NOT NULL AUTO_INCREMENT,
    `id_siswa` INTEGER NOT NULL,
    `nama_ayah` VARCHAR(50) NOT NULL,
    `no_hp_orang_tua` VARCHAR(20) NULL,
    `tempat_lahir_ayah` VARCHAR(20) NOT NULL,
    `tanggal_lahir_ayah` DATE NOT NULL,
    `pendidikan_ayah` VARCHAR(50) NOT NULL,
    `pekerjaan_ayah` VARCHAR(50) NOT NULL,
    `penghasilan_ayah` VARCHAR(50) NOT NULL,
    `nama_ibu` VARCHAR(50) NOT NULL,
    `tempat_lahir_ibu` VARCHAR(20) NOT NULL,
    `tanggal_lahir_ibu` DATE NOT NULL,
    `pendidikan_ibu` VARCHAR(50) NOT NULL,
    `pekerjaan_ibu` VARCHAR(50) NOT NULL,
    `penghasilan_ibu` VARCHAR(50) NOT NULL,

    INDEX `id_siswa`(`id_siswa`),
    PRIMARY KEY (`id_ortu`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `tb_pendaftaran` (
    `id_pendaftar` INTEGER NOT NULL AUTO_INCREMENT,
    `nisn` VARCHAR(15) NOT NULL,
    `nik` VARCHAR(16) NOT NULL,
    `no_kk` VARCHAR(16) NOT NULL,
    `jalur_pendaftaran` ENUM('umum', 'tahfidz', 'prestasi') NOT NULL,
    `jumlah_hafalan` VARCHAR(255) NULL,
    `tipe_siswa` ENUM('regular', 'bantuan') NULL DEFAULT 'regular',
    `status_seleksi` ENUM('proses', 'diterima') NOT NULL DEFAULT 'proses',
    `nama_lengkap` VARCHAR(100) NOT NULL,
    `email` VARCHAR(100) NULL,
    `tempat_lahir` VARCHAR(50) NOT NULL,
    `tanggal_lahir` DATE NOT NULL,
    `jenis_kelamin` ENUM('Laki laki', 'Perempuan') NOT NULL,
    `ukuran_baju` ENUM('S', 'M', 'L', 'XL', 'XXL') NOT NULL,
    `no_hp` VARCHAR(15) NOT NULL,
    `alamat_rumah` TEXT NOT NULL,
    `rt` VARCHAR(3) NOT NULL,
    `rw` VARCHAR(3) NOT NULL,
    `kode_pos` VARCHAR(10) NULL,
    `anak_ke` INTEGER NOT NULL,
    `jumlah_saudara` INTEGER NOT NULL,
    `asal_sekolah` VARCHAR(100) NOT NULL,
    `alamat_sekolah` VARCHAR(255) NULL,
    `tahun_lulus` YEAR NULL,
    `kode_pos_sekolah` VARCHAR(10) NOT NULL,
    `nama_ayah` VARCHAR(100) NOT NULL,
    `no_hp_orang_tua` VARCHAR(20) NULL,
    `tempat_lahir_ayah` VARCHAR(50) NOT NULL,
    `tanggal_lahir_ayah` DATE NOT NULL,
    `pendidikan_ayah` VARCHAR(50) NOT NULL,
    `pekerjaan_ayah` VARCHAR(50) NOT NULL,
    `penghasilan_ayah` VARCHAR(255) NOT NULL,
    `nama_ibu` VARCHAR(100) NOT NULL,
    `tempat_lahir_ibu` VARCHAR(50) NOT NULL,
    `tanggal_lahir_ibu` DATE NOT NULL,
    `pendidikan_ibu` VARCHAR(50) NOT NULL,
    `pekerjaan_ibu` VARCHAR(50) NOT NULL,
    `penghasilan_ibu` VARCHAR(255) NOT NULL,
    `created_at` TIMESTAMP(0) NOT NULL DEFAULT CURRENT_TIMESTAMP(0),
    `updated_at` TIMESTAMP(0) NOT NULL DEFAULT CURRENT_TIMESTAMP(0),

    PRIMARY KEY (`id_pendaftar`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `tb_prestasi` (
    `id_prestasi` INTEGER NOT NULL AUTO_INCREMENT,
    `id_siswa` INTEGER NOT NULL,
    `nama_prestasi` VARCHAR(150) NOT NULL,
    `jenis_prestasi` ENUM('Akademik', 'Non Akademik') NOT NULL,
    `tingkat` ENUM('Sekolah', 'Kecamatan', 'Kabupaten', 'Provinsi', 'Nasional', 'Internasional') NOT NULL,
    `peringkat` VARCHAR(20) NULL,
    `tahun` YEAR NOT NULL,
    `penyelenggara` VARCHAR(100) NULL,

    INDEX `id_siswa`(`id_siswa`),
    PRIMARY KEY (`id_prestasi`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `tb_siswa` (
    `id_siswa` INTEGER NOT NULL AUTO_INCREMENT,
    `NISN` VARCHAR(10) NOT NULL,
    `nik` VARCHAR(16) NOT NULL,
    `no_kk` VARCHAR(16) NOT NULL,
    `nama_lengkap` VARCHAR(50) NOT NULL,
    `email` VARCHAR(100) NULL,
    `tipe_siswa` ENUM('reguler', 'bantuan') NOT NULL DEFAULT 'reguler',
    `status_pembayaran` ENUM('belum_lunas', 'lunas') NOT NULL DEFAULT 'belum_lunas',
    `jalur_pendaftaran` ENUM('umum', 'tahfidz', 'prestasi') NOT NULL,
    `jumlah_hafalan` VARCHAR(255) NULL,
    `tempat_lahir` VARCHAR(50) NOT NULL,
    `tanggal_lahir` DATE NOT NULL,
    `jenis_kelamin` ENUM('Laki laki', 'Perempuan') NOT NULL,
    `ukuran_baju` ENUM('S', 'M', 'L', 'XL', 'XXL') NULL,
    `no_hp` VARCHAR(15) NOT NULL,
    `alamat` TEXT NOT NULL,
    `rt` VARCHAR(3) NULL,
    `rw` VARCHAR(3) NULL,
    `kode_pos` VARCHAR(10) NULL,
    `anak_ke` INTEGER NOT NULL,
    `jumlah_saudara` INTEGER NOT NULL,
    `asal_sekolah` VARCHAR(50) NOT NULL,
    `tahun_lulus` YEAR NOT NULL,
    `alamat_sekolah` VARCHAR(50) NOT NULL,
    `kode_pos_sekolah` INTEGER NULL,
    `created_at` TIMESTAMP(0) NOT NULL DEFAULT CURRENT_TIMESTAMP(0),
    `updated_at` TIMESTAMP(0) NOT NULL DEFAULT CURRENT_TIMESTAMP(0),

    UNIQUE INDEX `nisn`(`NISN`),
    PRIMARY KEY (`id_siswa`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `tb_users` (
    `id_user` INTEGER NOT NULL AUTO_INCREMENT,
    `nama` VARCHAR(250) NOT NULL,
    `email` VARCHAR(250) NOT NULL,
    `password` VARCHAR(255) NOT NULL,
    `no_telp` VARCHAR(15) NOT NULL,
    `role` ENUM('admin') NOT NULL,
    `created_at` TIMESTAMP(0) NOT NULL DEFAULT CURRENT_TIMESTAMP(0),
    `update_at` TIMESTAMP(0) NOT NULL DEFAULT CURRENT_TIMESTAMP(0),

    UNIQUE INDEX `unique_email`(`email`),
    PRIMARY KEY (`id_user`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `tb_daftar_ulang` (
    `id_daftar_ulang` INTEGER NOT NULL AUTO_INCREMENT,
    `id_pendaftar` INTEGER NOT NULL,
    `created_at` TIMESTAMP(0) NOT NULL DEFAULT CURRENT_TIMESTAMP(0),

    INDEX `id_pendaftar`(`id_pendaftar`),
    PRIMARY KEY (`id_daftar_ulang`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `tb_jenis_pembayaran` (
    `id_jenis_pembayaran` INTEGER NOT NULL AUTO_INCREMENT,
    `nama_pembayaran` VARCHAR(100) NOT NULL,
    `nominal` INTEGER NOT NULL,
    `status` ENUM('aktif', 'non-aktif') NOT NULL DEFAULT 'aktif',
    `created_at` TIMESTAMP(0) NOT NULL DEFAULT CURRENT_TIMESTAMP(0),
    `updated_at` TIMESTAMP(0) NOT NULL DEFAULT CURRENT_TIMESTAMP(0),

    PRIMARY KEY (`id_jenis_pembayaran`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `tb_pembayaran_daftar_ulang` (
    `id_pembayaran_daftar_ulang` INTEGER NOT NULL AUTO_INCREMENT,
    `id_daftar_ulang` INTEGER NOT NULL,
    `id_siswa` INTEGER NULL,
    `id_jenis_pembayaran` INTEGER NOT NULL,
    `nominal` INTEGER NOT NULL,
    `tanggal_bayar` DATE NULL,
    `metode_pembayaran` ENUM('cash', 'transfer') NOT NULL,
    `status` ENUM('belum', 'cicil', 'lunas', 'ditolak') NULL DEFAULT 'belum',
    `approved_by` VARCHAR(255) NULL,
    `bukti_pembayaran` VARCHAR(255) NULL,
    `created_at` TIMESTAMP(0) NOT NULL DEFAULT CURRENT_TIMESTAMP(0),
    `updated_at` TIMESTAMP(0) NOT NULL DEFAULT CURRENT_TIMESTAMP(0),

    INDEX `id_daftar_ulang`(`id_daftar_ulang`),
    INDEX `id_jenis_pembayaran`(`id_jenis_pembayaran`),
    INDEX `id_siswa`(`id_siswa`),
    PRIMARY KEY (`id_pembayaran_daftar_ulang`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `tb_pembayaran_pendaftaran` (
    `id_bayar_pendaftaran` INTEGER NOT NULL AUTO_INCREMENT,
    `id_pendaftaran` INTEGER NOT NULL,
    `nominal` INTEGER NOT NULL DEFAULT 200000,
    `tanggal_bayar` DATE NULL DEFAULT (curdate()),
    `metode_pembayaran` ENUM('cash', 'transfer') NULL DEFAULT 'cash',
    `status` ENUM('belum', 'cicil', 'lunas', 'ditolak') NULL DEFAULT 'belum',
    `approved_by` VARCHAR(255) NULL,
    `bukti_pembayaran` VARCHAR(255) NULL,
    `created_at` TIMESTAMP(0) NOT NULL DEFAULT CURRENT_TIMESTAMP(0),
    `updated_at` TIMESTAMP(0) NOT NULL DEFAULT CURRENT_TIMESTAMP(0),

    INDEX `id_pendaftaran`(`id_pendaftaran`),
    PRIMARY KEY (`id_bayar_pendaftaran`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `tb_prestasi_pendaftar` (
    `id_prestasi_pendaftar` INTEGER NOT NULL AUTO_INCREMENT,
    `id_pendaftar` INTEGER NOT NULL,
    `nama_prestasi` VARCHAR(150) NOT NULL,
    `jenis_prestasi` ENUM('Akademik', 'Non Akademik') NULL,
    `tingkat` ENUM('Sekolah', 'Kecamatan', 'Kabupaten', 'Provinsi', 'Nasional', 'Internasional') NULL,
    `peringkat` VARCHAR(20) NULL,
    `tahun` YEAR NULL,
    `penyelenggara` VARCHAR(100) NULL,

    INDEX `idx_pendaftar`(`id_pendaftar`),
    PRIMARY KEY (`id_prestasi_pendaftar`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- AddForeignKey
ALTER TABLE `tb_dokumen` ADD CONSTRAINT `tb_dokumen_ibfk_1` FOREIGN KEY (`id_siswa`) REFERENCES `tb_siswa`(`id_siswa`) ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE `tb_orang_tua` ADD CONSTRAINT `tb_orang_tua_ibfk_1` FOREIGN KEY (`id_siswa`) REFERENCES `tb_siswa`(`id_siswa`) ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE `tb_prestasi` ADD CONSTRAINT `tb_prestasi_ibfk_1` FOREIGN KEY (`id_siswa`) REFERENCES `tb_siswa`(`id_siswa`) ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE `tb_daftar_ulang` ADD CONSTRAINT `tb_daftar_ulang_ibfk_1` FOREIGN KEY (`id_pendaftar`) REFERENCES `tb_pendaftaran`(`id_pendaftar`) ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE `tb_pembayaran_daftar_ulang` ADD CONSTRAINT `tb_pembayaran_daftar_ulang_ibfk_1` FOREIGN KEY (`id_daftar_ulang`) REFERENCES `tb_daftar_ulang`(`id_daftar_ulang`) ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE `tb_pembayaran_daftar_ulang` ADD CONSTRAINT `tb_pembayaran_daftar_ulang_ibfk_2` FOREIGN KEY (`id_jenis_pembayaran`) REFERENCES `tb_jenis_pembayaran`(`id_jenis_pembayaran`) ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE `tb_pembayaran_daftar_ulang` ADD CONSTRAINT `tb_pembayaran_daftar_ulang_ibfk_3` FOREIGN KEY (`id_siswa`) REFERENCES `tb_siswa`(`id_siswa`) ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE `tb_pembayaran_pendaftaran` ADD CONSTRAINT `tb_pembayaran_pendaftaran_ibfk_1` FOREIGN KEY (`id_pendaftaran`) REFERENCES `tb_pendaftaran`(`id_pendaftar`) ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE `tb_prestasi_pendaftar` ADD CONSTRAINT `fk_pendaftaran_prestasi` FOREIGN KEY (`id_pendaftar`) REFERENCES `tb_pendaftaran`(`id_pendaftar`) ON DELETE CASCADE ON UPDATE CASCADE;
