# Product Requirements Document — Kids Money

**Versi:** 1.0 (draf untuk validasi)  
**Tanggal:** 22 Desember 2026  
**Platform utama:** Android  
**Bahasa awal:** Bahasa Indonesia  
**Pemilik produk:** Sri Devi / tim Kids Money  
**Status:** Untuk ditinjau dan disepakati sebelum implementasi desain final

## 1. Ringkasan produk

Kids Money adalah aplikasi pendamping keluarga untuk mengajarkan anak mengelola uang dengan cara yang sederhana dan aman. Orang tua membuat profil anak, mencatat uang masuk dan keluar, membagi saldo ke beberapa dompet, membuat target tabungan, serta memberi misi berhadiah. Anak melihat saldo dan misi dalam mode anak. Orang tua tetap mengendalikan pencatatan, persetujuan misi, dan akses ke fitur pengelolaan.

Aplikasi menggunakan Bahasa Indonesia dan Rupiah. Setiap keluarga memiliki akun orang tua. Data anak dan aktivitas keuangannya harus terisolasi antar-akun.

## 2. Masalah dan peluang

Orang tua membutuhkan cara yang konsisten untuk mengajarkan uang saku, menabung, berbagi, dan tanggung jawab. Catatan manual mudah hilang dan sulit dipahami anak. Aplikasi perlu menyederhanakan pencatatan tanpa membuat anak harus membuka rekening bank atau melakukan pembayaran digital.

Kids Money berfokus pada pencatatan dan edukasi keluarga. Produk tidak menyimpan uang sungguhan, memproses pembayaran, atau terhubung ke rekening bank pada versi awal.

## 3. Tujuan produk dan ukuran keberhasilan

### Tujuan

- Membantu orang tua membuat akun dan profil anak dengan alur yang jelas.
- Membuat pencatatan uang saku dapat dilakukan dalam beberapa langkah.
- Membuat anak memahami saldo, misi, dan tujuan menabung melalui tampilan yang ramah anak.
- Melindungi data akun orang tua dan data anak.
- Menyediakan aplikasi Android yang dapat dipasang, diperbarui, dan dipakai dengan koneksi internet yang wajar.

### Metrik keberhasilan awal

Nilai target final perlu disetujui pemilik produk. Metrik berikut menjadi definisi pengukuran awal:

| Metrik | Definisi | Target awal |
|---|---|---:|
| Keberhasilan aktivasi | Pengguna baru menyelesaikan verifikasi/login dan membuat profil anak pertama | ≥ 70% dalam 7 hari |
| Keberhasilan pendaftaran | Pendaftaran yang berakhir dengan sesi akun aktif atau instruksi verifikasi yang jelas | ≥ 90% dari upaya valid |
| Keberhasilan pencatatan | Transaksi valid tersimpan dan muncul pada saldo serta riwayat | ≥ 99% pada uji rilis |
| Kegagalan karena jaringan | Pengguna mendapat pesan pemulihan yang benar, bukan layar macet | 100% pada skenario uji jaringan |
| Retensi awal | Akun aktif kembali dalam 7 hari setelah aktivasi | Tetapkan baseline pada beta |
| Crash-free sessions | Sesi tanpa crash pada rilis beta | ≥ 99% pada beta terbatas |

Target ini adalah sasaran produk awal, bukan hasil pengukuran yang sudah tercapai.

## 4. Pengguna dan kebutuhan

### Persona A — Orang tua/pengasuh

- Membuat dan mengelola satu atau beberapa profil anak.
- Mencatat uang masuk dan keluar dalam Rupiah.
- Menentukan misi dan nilai imbalan.
- Menyetujui penyelesaian misi sebelum imbalan dicatat.
- Melihat riwayat dan saldo dengan cepat.
- Memerlukan kejelasan tentang data yang disimpan dan kendali untuk keluar atau menghapus akun.

### Persona B — Anak

- Melihat jumlah uang dan pembagian ke dompet jajan, tabungan, serta berbagi.
- Melihat target tabungan dan misi yang diberikan orang tua.
- Mengajukan misi selesai untuk persetujuan orang tua.
- Tidak boleh mengubah saldo atau menyetujui pembayaran sendiri.

### Persona C — Pengelola/support

- Membantu masalah akses dan rilis.
- Tidak boleh melihat password, PIN, atau isi data keluarga tanpa dasar dan izin yang sesuai.
- Memerlukan prosedur untuk insiden keamanan, permintaan hapus data, serta gangguan layanan.

## 5. Prinsip produk dan desain

- **Jelas untuk orang tua:** informasi saldo, tombol, dan dampak tindakan tidak ambigu.
- **Ramah anak tanpa kekanak-kanakan:** ilustrasi dan warna hangat, tetapi angka tetap terbaca dan navigasi sederhana.
- **Aman secara default:** anak tidak mengelola akun atau melakukan transaksi keuangan nyata.
- **Tidak mengandalkan warna saja:** status transaksi dan misi selalu memiliki label atau ikon.
- **Ringkas di ponsel:** halaman tidak memaksa pengguna menggulir berlebihan untuk tindakan utama.
- **Tidak menutupi fungsi:** dialog, banner, keyboard, dan snackbar tidak boleh menutupi tombol penting.
- **Aksesibel:** target sentuh nyaman, kontras cukup, ukuran teks dapat diperbesar, label dibaca pembaca layar.

### Arah visual awal

Gunakan identitas logo Kids Money dan palet hijau yang sudah ada sebagai dasar, lalu lengkapi dengan warna netral hangat, aksen kuning untuk tabungan, dan aksen coral untuk perhatian. Gunakan tipografi yang mudah dibaca. Hindari kartu besar yang membuat formulir terasa sempit atau layar tampak seperti halaman demo. Setiap halaman harus memiliki hierarki judul, deskripsi, konten utama, dan tindakan utama yang konsisten.

Nilai warna, font final, ilustrasi, dan contoh aplikasi rujukan harus disepakati pada tahap desain visual.

## 6. Ruang lingkup

### Termasuk dalam rilis awal

- Splash screen native bermerek dan alur startup yang tidak macet.
- Onboarding produk singkat untuk orang tua pada penggunaan pertama.
- Daftar, verifikasi email, login, logout, dan pemulihan password.
- Profil orang tua dan pengaturan akun dasar.
- Pembuatan, pemilihan, dan pengelolaan profil anak.
- Tiga dompet: Jajan (`spend`), Tabungan (`save`), dan Berbagi (`share`).
- Pencatatan pemasukan dan pengeluaran dalam Rupiah.
- Riwayat transaksi.
- Target tabungan dan kontribusi dari dompet tabungan.
- Misi dengan nilai imbalan dan alur pengajuan serta persetujuan orang tua.
- Mode orang tua dan mode anak dengan perpindahan yang jelas.
- PIN orang tua sebagai pengunci lokal tambahan, jika fitur ini tetap dipertahankan setelah tinjauan keamanan.
- Status loading, kosong, offline, error, dan percobaan ulang.
- Privacy policy, syarat penggunaan, bantuan, dan proses permintaan penghapusan akun/data.
- Build Android rilis dengan izin jaringan, HTTPS, signing key konsisten, dan backend Supabase.

### Tidak termasuk dalam rilis awal

- Rekening bank, dompet digital, kartu pembayaran, atau transfer uang sungguhan.
- Pembelian dalam aplikasi, langganan premium, iklan, atau monetisasi yang belum ditentukan.
- Chat, jejaring sosial, leaderboard publik, atau berbagi data antarkeluarga.
- Pengawasan lokasi, kontak, kamera, mikrofon, atau permission Android yang tidak diperlukan.
- Dukungan iOS dan web, kecuali disetujui sebagai proyek terpisah.
- Sistem reward marketplace atau penukaran uang secara otomatis.

### Usulan fitur fase berikutnya

Fitur berikut direkomendasikan karena memperluas pembelajaran keluarga tanpa memproses uang sungguhan. Fitur ini belum menjadi bagian rilis awal sampai prioritas dan desainnya disetujui.

- **Permintaan uang dari anak:** anak mengirim nominal dan alasan. Orang tua menyetujui atau menolak. Persetujuan tidak mengirim uang otomatis; orang tua tetap mencatat uang yang benar-benar diberikan.
- **Laporan mingguan keluarga:** orang tua melihat ringkasan pemasukan, pengeluaran, perubahan tiga saldo dompet, misi, dan progres target. Laporan bersifat privat dan tidak membandingkan anak dengan keluarga lain.
- **Belajar finansial singkat:** anak mendapat kartu pelajaran dan kuis sederhana tentang membedakan kebutuhan/keinginan, menabung, berbagi, dan membuat anggaran. Konten disesuaikan kelompok usia dan tidak memberi saran investasi.

## 7. Istilah dan perbedaan layar

Istilah **splash** digunakan untuk layar pembuka singkat saat aplikasi diluncurkan. Splash bukan halaman login dan bukan halaman promosi.

- **Native launch splash:** layar sistem bermerek yang tampak saat aplikasi baru dimulai atau proses aplikasi dibuat ulang.
- **In-app startup/loading:** layar aplikasi saat memeriksa sesi, menyiapkan konfigurasi, atau mengambil data setelah native splash.
- **Onboarding:** pengenalan fitur untuk pengguna baru. Onboarding dapat dilewati dan tidak muncul setiap kali aplikasi dibuka.
- **Halaman masuk/daftar:** halaman autentikasi. Halaman ini tampil jika belum ada sesi yang sah.

## 8. Alur utama pengguna

### Pengguna baru

1. Pengguna membuka aplikasi.
2. Splash native Kids Money tampil selama proses startup.
3. Aplikasi memeriksa konfigurasi dan status sesi.
4. Jika ini penggunaan pertama, aplikasi menampilkan onboarding singkat. Pengguna dapat melewati onboarding.
5. Pengguna memilih daftar akun orang tua.
6. Pengguna mengisi nama, email, password, persetujuan yang dibutuhkan, lalu mengirim formulir.
7. Jika verifikasi email aktif, aplikasi menjelaskan bahwa akun perlu diverifikasi dan menyediakan kirim ulang email.
8. Setelah autentikasi berhasil, pengguna membuat profil anak pertama.
9. Aplikasi menampilkan dashboard orang tua dengan kondisi kosong yang menjelaskan langkah berikutnya.

### Pengguna kembali

1. Splash native tampil singkat.
2. Aplikasi memulihkan sesi lokal dengan aman.
3. Jika sesi masih sah, tampilkan in-app loading saat data dimuat, lalu dashboard.
4. Jika sesi tidak sah atau kedaluwarsa, tampilkan halaman masuk dengan pesan yang dapat dipahami.
5. Jika jaringan tidak tersedia, jangan biarkan splash terus berputar. Tampilkan halaman pemulihan dengan tombol coba lagi.

### Siklus misi anak

1. Orang tua membuat misi dan memasukkan imbalan dalam Rupiah.
2. Misi muncul pada mode anak sebagai aktif.
3. Anak memilih “Saya sudah selesai”. Status berubah menjadi menunggu persetujuan.
4. Orang tua meninjau dan memilih setujui atau kembalikan untuk diperbaiki.
5. Saat disetujui, misi selesai dan imbalan masuk ke dompet yang ditetapkan.
6. Sistem menyimpan pencatatan perubahan secara konsisten sehingga saldo dan riwayat cocok.

### Siklus transaksi

1. Orang tua memilih anak.
2. Orang tua memilih catat pemasukan atau pengeluaran.
3. Orang tua mengisi deskripsi, nominal positif, jenis transaksi, dan dompet.
4. Sebelum menyimpan, aplikasi memperlihatkan ringkasan dampak terhadap saldo.
5. Pengeluaran yang melebihi saldo dompet ditolak dengan pesan yang jelas.
6. Jika penyimpanan gagal, saldo tidak boleh berubah seolah transaksi berhasil.
7. Transaksi yang berhasil muncul di riwayat dan saldo terbaru.

## 9. Spesifikasi layar

### 9.1 Native splash screen

**Tujuan:** memberi identitas saat aplikasi dimulai tanpa membuat pengguna mengira aplikasi macet.

**Konten:**

- Logo Kids Money di tengah.
- Latar sesuai palet brand dan mode terang/gelap yang dipilih.
- Nama aplikasi dapat ditampilkan sebagai wordmark jika logo saja tidak cukup dikenali.
- Tidak ada tombol, iklan, formulir, atau pesan promosi.

**Perilaku:**

- Tampil hanya selama sistem menyiapkan aplikasi.
- Durasi mengikuti waktu startup aktual. Jangan menambahkan jeda buatan.
- Tidak menunggu respons server sebelum menampilkan frame pertama aplikasi.
- Jika inisialisasi backend memerlukan waktu, pindah ke layar loading in-app yang memiliki indikator dan pesan.
- Jika startup gagal, sediakan tindakan coba lagi atau lanjut ke mode yang memang aman dan didukung. Jangan diam-diam menampilkan data demo seolah data akun tersimpan.
- Tidak boleh berakhir pada layar putih/hitam tanpa pesan.
- Setelah sesi diperiksa, arahkan ke onboarding, login, atau dashboard sesuai status.

**Kriteria penerimaan:**

- Logo dan latar tampil utuh pada Realme C33 serta ukuran layar Android umum.
- Splash tidak menampilkan konten contoh Flutter atau merek selain Kids Money.
- Tidak macet tanpa batas saat server offline.
- Splash tidak muncul kembali saat pengguna hanya berpindah antarhalaman.

### 9.2 In-app startup dan loading

- Tampilkan indikator progress atau skeleton yang sesuai konteks.
- Sertakan pesan singkat seperti “Memuat data keluarga…” jika menunggu respons backend.
- Jika proses gagal, tampilkan sebab umum dan tombol “Coba lagi”.
- Jangan mengulang permintaan tanpa batas atau mengubah data lokal tanpa persetujuan.
- Beri batas waktu permintaan jaringan dan tangani pembatalan saat halaman ditutup.

### 9.3 Onboarding

Maksimal tiga halaman pendek:

1. **Belajar dari uang saku:** jelaskan pencatatan dan tiga dompet.
2. **Menabung dengan tujuan:** jelaskan target tabungan.
3. **Misi bersama orang tua:** jelaskan tugas dan persetujuan orang tua.

Setiap halaman memiliki ilustrasi, judul, satu deskripsi ringkas, indikator langkah, tombol “Lanjut”, dan “Lewati”. Halaman terakhir memakai tindakan “Mulai”. Simpan status onboarding pada perangkat. Pengguna tetap dapat membuka ringkasan fitur dari bantuan.

### 9.4 Masuk

- Logo dan sambutan ringkas.
- Input email dan password dengan label yang terlihat.
- Tampilkan/sembunyikan password.
- Tombol “Masuk” dengan status memproses dan pencegahan klik berulang.
- Tautan “Lupa password?” dan “Buat akun”.
- Validasi email dan panjang password sebelum permintaan dikirim.
- Pesan error membedakan kredensial salah, email belum diverifikasi, server tidak terjangkau, dan gangguan sementara.
- Jangan pernah mencetak password atau token ke log.

### 9.5 Daftar akun orang tua

- Input nama orang tua, email, password, dan konfirmasi password bila dipilih dalam desain.
- Tampilkan aturan password sebelum kirim.
- Kotak persetujuan kebijakan privasi dan syarat penggunaan dengan tautan yang dapat dibuka.
- Tombol daftar menunjukkan proses yang berjalan dan tidak dapat ditekan berulang.
- Sesudah daftar, tampilkan layar status yang menyebut alamat tujuan secara sebagian tersamarkan, instruksi verifikasi, kirim ulang email, ubah alamat email, dan kembali ke login.
- Jika email sudah terdaftar, sarankan masuk atau reset password tanpa membocorkan informasi yang tidak perlu.

### 9.6 Reset password

- Pengguna memasukkan email.
- Aplikasi mengirim tautan reset melalui Supabase Auth.
- Aplikasi menampilkan status pengiriman tanpa mengungkap apakah alamat email milik akun tertentu bila kebijakan privasi memerlukan respons generik.
- Tautan membuka aplikasi atau halaman aman untuk membuat password baru.
- Tautan kedaluwarsa memiliki jalur meminta tautan baru.

### 9.7 Dashboard orang tua

- Sapaan dan identitas akun.
- Pemilih profil anak yang jelas.
- Ringkasan total saldo dan tiga saldo dompet.
- Tindakan utama: catat transaksi, buat misi, dan tambah target.
- Ringkasan transaksi terbaru, misi yang menunggu persetujuan, dan progres target.
- Empty state saat belum ada anak, transaksi, misi, atau target.
- Tampilkan tanggal dan nilai Rupiah dengan format Indonesia.
- Jika data sedang diperbarui, hindari angka sementara yang tampak sebagai saldo final.

### 9.8 Profil anak

- Daftar anak dengan nama, kelompok usia, avatar, dan ringkasan saldo.
- Tambah dan edit profil anak.
- Validasi nama wajib dan panjang maksimum yang disepakati.
- Kelompok usia sesuai skema saat ini: 5–7, 8–10, 11–13, dan 14+.
- Avatar dipilih dari koleksi aman; input emoji bebas tidak wajib.
- Penghapusan profil meminta konfirmasi dan menjelaskan bahwa data terkait dapat ikut terhapus.
- Pemilihan anak memperbarui dashboard, riwayat, misi, dan target secara konsisten.

### 9.9 Dompet dan transaksi

- Dompet: Jajan, Tabungan, Berbagi.
- Setiap dompet menampilkan saldo dan deskripsi singkat.
- Form transaksi memuat jenis, nominal, deskripsi, dompet, dan tanggal jika tanggal dapat diedit.
- Nominal harus bilangan Rupiah positif tanpa pecahan.
- Pengeluaran tidak dapat membuat saldo negatif.
- Riwayat mendukung tampilan tanggal, jenis, dompet, deskripsi, dan jumlah.
- Sediakan filter rentang waktu/jenis/dompet jika performa dan kompleksitas memungkinkan.
- Setiap simpan memiliki hasil berhasil/gagal yang jelas dan mencegah transaksi ganda.
- Mutasi saldo dan pencatatan transaksi harus atomik di backend.

### 9.10 Misi

- Orang tua dapat membuat, mengubah, membatalkan, dan melihat status misi.
- Form memuat judul, deskripsi opsional, nilai imbalan, dan tenggat opsional.
- Status: aktif, menunggu persetujuan, selesai, dibatalkan.
- Anak hanya dapat mengajukan misi aktif.
- Persetujuan menyimpan aktor dan waktu persetujuan.
- Penghargaan masuk satu kali saja; pengulangan persetujuan harus ditolak.
- Pembatalan misi yang sudah disetujui tidak boleh diam-diam membalikkan transaksi.

### 9.11 Target tabungan

- Orang tua dapat membuat target dengan judul, jumlah target, gambar/ikon opsional, dan tenggat opsional.
- Tampilkan jumlah terkumpul, target, progres, dan persentase.
- Kontribusi mengurangi dompet Tabungan dan menaikkan progres target secara atomik.
- Kontribusi tidak boleh melebihi saldo tersedia atau sisa kebutuhan target.
- Target tercapai memiliki status dan animasi ringan yang dapat dinonaktifkan.
- Edit dan hapus target mengikuti aturan yang jelas dan tercatat.

### 9.12 Mode anak

- Tampilan memakai bahasa sederhana dan target sentuh besar.
- Tampilkan saldo dan ketiga dompet tanpa akses ke email atau pengaturan akun orang tua.
- Anak dapat melihat misi dan mengirim permintaan selesai.
- Anak tidak dapat menambah atau menghapus saldo, transaksi, profil, atau target.
- Perpindahan keluar dari mode anak memerlukan gerakan/tindakan yang dipahami orang tua dan autentikasi lokal yang ditetapkan.
- Jangan menganggap PIN lokal sebagai pengganti autentikasi server atau perlindungan data backend.

### 9.13 Pengaturan dan bantuan

- Profil akun, ubah email/password, keluar, dan status sesi.
- Pengaturan PIN orang tua jika dipertahankan.
- Kebijakan privasi, syarat penggunaan, lisensi, versi aplikasi, dan kontak dukungan.
- Permintaan ekspor dan penghapusan akun/data dengan konfirmasi.
- FAQ untuk pendaftaran, verifikasi email, update, dan error koneksi.

### 9.14 Permintaan uang dari anak — usulan fase berikutnya

- Anak mengirim permintaan dengan nominal positif dan alasan singkat.
- Anak dapat melihat status: menunggu, disetujui, atau ditolak.
- Orang tua dapat menyetujui atau menolak dan menambahkan catatan opsional.
- Persetujuan tidak mengubah saldo secara otomatis. Setelah uang benar-benar diberikan, orang tua mencatatnya sebagai pemasukan.
- Permintaan yang sudah diputuskan tidak dapat diproses dua kali. Perubahan status dan aktor dicatat.
- Orang tua dapat membatasi jumlah permintaan yang belum diputuskan untuk mencegah spam.

### 9.15 Laporan mingguan keluarga — usulan fase berikutnya

- Tampilkan ringkasan per anak untuk periode kalender yang jelas.
- Tampilkan total pemasukan, pengeluaran, saldo akhir per dompet, target yang bertambah, dan misi yang selesai.
- Sediakan kalimat edukatif yang netral, misalnya “Tabungan bertambah RpX minggu ini”. Hindari menghakimi atau memberi label anak boros.
- Laporan hanya terlihat oleh akun orang tua dan tidak membandingkan antar-keluarga.
- Jika data belum lengkap atau offline, tampilkan waktu pembaruan dan jangan menyajikan hasil parsial sebagai laporan final.

### 9.16 Belajar finansial singkat — usulan fase berikutnya

- Sajikan satu pelajaran singkat dengan contoh sehari-hari, ilustrasi, dan satu kuis sederhana.
- Materi dikelompokkan berdasarkan rentang usia anak.
- Topik awal: kebutuhan dan keinginan, tujuan menabung, berbagi, membandingkan harga sederhana, dan merencanakan uang saku.
- Jawaban kuis memberi umpan balik yang ramah dan penjelasan singkat. Kegagalan menjawab tidak mengurangi saldo atau hak anak.
- Orang tua dapat melihat topik yang sudah dibuka. Tidak ada leaderboard publik, iklan, atau pembelian hadiah.
- Konten dan kelompok umur harus ditinjau orang dewasa sebelum dirilis.

## 10. Persyaratan fungsional

| ID | Prioritas | Persyaratan | Kriteria penerimaan ringkas |
|---|---|---|---|
| FR-001 | P0 | Aplikasi membuka native splash Kids Money | Splash hanya tampil saat startup dan tidak macet saat backend lambat |
| FR-002 | P0 | Startup memeriksa sesi secara aman | Sesi sah menuju dashboard; sesi tidak sah menuju login |
| FR-003 | P0 | Daftar/login email-password | Input valid, status proses, sukses/error yang spesifik, tanpa klik ganda |
| FR-004 | P0 | Pemulihan dan verifikasi email | Pengguna dapat meminta ulang verifikasi/reset password |
| FR-005 | P0 | Profil anak | Orang tua dapat membuat, melihat, memilih, mengubah, dan menghapus sesuai aturan |
| FR-006 | P0 | Tiga dompet Rupiah | Saldo konsisten dengan transaksi tersimpan |
| FR-007 | P0 | Pemasukan/pengeluaran | Pengeluaran tidak melebihi saldo; backend mencegah transaksi ganda |
| FR-008 | P0 | Isolasi data keluarga | Akun A tidak dapat membaca/mengubah data akun B |
| FR-009 | P0 | Mode anak dan misi | Anak dapat mengajukan selesai; hanya orang tua dapat menyetujui |
| FR-010 | P0 | Status jaringan/loading/error | Semua permintaan penting memiliki progress, timeout, error, dan retry |
| FR-011 | P0 | Internet permission dan HTTPS | APK release memiliki permission INTERNET; koneksi server hanya HTTPS |
| FR-012 | P0 | Hapus akun/data | Tersedia alur yang menjelaskan dampak dan meminta konfirmasi |
| FR-013 | P1 | Onboarding | Hanya tampil pada penggunaan pertama dan dapat dilewati |
| FR-014 | P1 | Target tabungan | Kontribusi atomik, progres dan saldo tetap sinkron |
| FR-015 | P1 | Filter riwayat | Filter tidak mengubah atau menghilangkan catatan sumber |
| FR-016 | P1 | Notifikasi pengingat | Hanya dikembangkan setelah aturan privasi, izin, dan preferensi disetujui |
| FR-017 | P2 | Permintaan uang anak | Orang tua menyetujui/menolak; persetujuan tidak mentransfer atau menambah saldo otomatis |
| FR-018 | P2 | Laporan mingguan keluarga | Ringkasan privat konsisten dengan transaksi dan menyebut periode/waktu pembaruan |
| FR-019 | P2 | Pelajaran finansial dan kuis | Konten sesuai kelompok usia; hasil kuis tidak mengubah saldo atau memberi tekanan sosial |

**P0** adalah syarat rilis publik. **P1** adalah fitur yang dapat masuk setelah rilis awal atau setelah kapasitas disetujui.

## 11. Persyaratan data dan backend

### Entitas utama

- **Parent account:** identitas autentikasi Supabase; ID berasal dari sistem auth.
- **Child profile:** `id`, `user_id`, `name`, `age_group`, `avatar`, `created_at`.
- **Wallet:** `child_id`, `wallet_type`, `balance`, `updated_at`; tipe saat ini `spend`, `save`, `share`.
- **Transaction:** `child_id`, `description`, `amount`, `wallet_type`, `type`, `category`, `created_at`.
- **Savings goal:** `child_id`, `title`, `current_amount`, `target_amount`, `created_at` dan status/tenggat bila ditambahkan.
- **Task:** `child_id`, `title`, `reward_amount`, `status`, `created_at`; versi final perlu menyimpan waktu/aktor pengajuan dan persetujuan.
- **Allowance request (fase berikutnya):** `child_id`, `amount`, `reason`, `status`, waktu dibuat, dan waktu/aktor keputusan orang tua. Entitas ini adalah permintaan, bukan transaksi atau saldo.
- **Weekly report (fase berikutnya):** dihitung dari transaksi, saldo, target, dan misi; penyimpanan snapshot hanya diperlukan jika ada kebutuhan audit atau pengiriman laporan.
- **Learning content (fase berikutnya):** `content_id`, rentang usia, topik, materi, pertanyaan, dan jawaban; progres belajar terpisah dari data uang.

### Aturan integritas

- Nilai uang berupa integer Rupiah, bukan floating point.
- Saldo tidak boleh negatif.
- Pencatatan transaksi harus mengubah saldo dan riwayat dalam satu operasi server.
- Persetujuan misi dan pembayaran imbalan harus idempoten.
- Setiap tabel keluarga menerapkan RLS berdasarkan kepemilikan profil anak.
- Operasi penghapusan mengikuti relasi dan kebijakan retensi data yang dipublikasikan.
- Publishable/anon key boleh ada pada aplikasi; `service_role` key tidak boleh ada pada APK, repo, atau log.
- Jangan memasukkan email, password, token sesi, PIN, atau data anak ke analytics/log tanpa kebutuhan dan persetujuan yang sah.

## 12. Keamanan, privasi, dan perlindungan anak

- Aplikasi ditujukan untuk digunakan bersama orang tua. Persetujuan dan kontrol akun berada pada orang tua.
- Kumpulkan hanya data yang diperlukan untuk fungsi inti.
- Jelaskan data yang dikumpulkan, tujuan penggunaan, penyimpanan, retensi, dan cara menghapusnya dalam privacy policy.
- Tetapkan kebijakan umur penggunaan dan parental consent setelah tinjauan hukum untuk pasar peluncuran.
- Gunakan HTTPS, session storage yang sesuai, refresh token aman, RLS, dan signing key yang dikelola di secrets.
- Uji akses tanpa autentikasi, lintas akun, IDOR, serta skenario token kedaluwarsa.
- PIN lokal disimpan dengan secure storage. Sediakan batas percobaan dan perilaku setelah aplikasi di-restart. Jangan menyimpan PIN sebagai teks biasa.
- Jangan meminta permission perangkat yang tidak diperlukan.
- Prosedur support tidak boleh meminta password atau kode OTP pengguna.
- Siapkan respons insiden untuk kebocoran data atau kompromi signing key.

## 13. Persyaratan nonfungsional

### Performa

- Tampilkan frame aplikasi pertama tanpa menunggu permintaan server.
- Operasi layar inti menunjukkan umpan balik segera.
- Permintaan jaringan memiliki timeout dan tidak mengunci seluruh aplikasi.
- Dashboard tetap dapat digulir pada ponsel kelas bawah seperti Realme C33.

### Ketersediaan dan jaringan

- Tampilkan status offline dan cara mencoba kembali.
- Jangan menyimpan perubahan uang seolah berhasil jika backend belum mengonfirmasi.
- Strategi offline-write harus diputuskan terpisah. Sampai ada strategi konflik, operasi uang memerlukan koneksi.
- Uji Wi-Fi, data seluler, DNS gagal, server tidak tersedia, dan sesi kedaluwarsa.

### Kompatibilitas

- Android menjadi platform rilis awal.
- APK mendukung ABI yang diperlukan untuk perangkat Android sasaran.
- Uji Android 12 pada Realme C33 serta versi Android minimum dan maksimum yang akan dinyatakan.
- Teks, keyboard, status bar, navigation bar, safe area, dan ukuran font harus diuji pada layar kecil dan besar.
- Versi minimum Android dan perangkat sasaran final: TBD oleh pemilik produk.

### Aksesibilitas dan lokalitas

- Bahasa antarmuka awal Bahasa Indonesia.
- Format angka menggunakan pemisah ribuan yang sesuai dan awalan `Rp`.
- Tanggal menggunakan lokalitas Indonesia.
- Kontras teks dan komponen memenuhi target WCAG 2.2 AA sejauh dapat diterapkan pada aplikasi native.
- Mendukung ukuran teks sistem, pembaca layar, dan navigasi keyboard/aksesibilitas.

## 14. Analitik dan dukungan operasional

Analitik hanya mengumpulkan peristiwa produk minimum dan tidak memuat data sensitif. Peristiwa yang disetujui dapat mencakup `onboarding_completed`, `signup_started`, `signup_succeeded`, `child_profile_created`, `transaction_saved`, `task_approved`, serta `goal_created`.

Jangan merekam nama anak, email mentah, nominal transaksi, deskripsi transaksi, password, token, atau PIN di analytics. Pilihan vendor, masa retensi, persetujuan, dan kebijakan analytics: TBD.

Dukungan perlu memiliki tautan bantuan, alamat support resmi, template pelaporan bug, versi aplikasi, dan ID insiden yang tidak memuat data sensitif.

## 15. Rilis dan distribusi

- Distribusi awal dapat melalui APK yang ditandatangani untuk pengujian terbatas atau pembeli awal.
- APK harus memiliki package ID stabil, signing key rilis konsisten, permission internet, endpoint HTTPS, serta checksum SHA-256.
- Update harus memakai signing key yang sama agar dapat dipasang sebagai pembaruan.
- Peringatan browser/Play Protect untuk instalasi dari luar Play Store tidak dapat dijanjikan hilang. Jangan meminta pengguna menonaktifkan perlindungan.
- Berikan halaman unduh yang mencantumkan nama aplikasi, versi, tanggal build, ukuran file, checksum, changelog, petunjuk update, privacy policy, dan support.
- Sebelum distribusi komersial, tetapkan harga, refund policy, versi aplikasi, kepemilikan signing key, dan proses update.
- Jalur Google Play internal/closed testing tetap menjadi opsi distribusi resmi, tetapi bukan ketergantungan untuk menguji APK secara terbatas.

## 16. QA dan rencana pengujian

### Pengujian alur

- First launch: native splash → onboarding → daftar → verifikasi → profil anak → dashboard.
- Returning user: splash → pulihkan sesi → loading → dashboard.
- Login gagal, email belum diverifikasi, reset password, kirim ulang email, logout, dan sesi kedaluwarsa.
- Membuat/mengubah/menghapus profil anak.
- Pemasukan, pengeluaran, saldo kurang, nominal invalid, koneksi terputus saat simpan, dan retry.
- Misi aktif → pengajuan anak → persetujuan/penolakan orang tua → imbalan sekali saja.
- Target dibuat → kontribusi → target tercapai → saldo tabungan berkurang sesuai nilai.
- Permintaan uang anak → keputusan orang tua → saldo tidak berubah sampai transaksi aktual dicatat.
- Laporan mingguan dicocokkan dengan transaksi sumber, batas periode, dan zona waktu yang digunakan.
- Pelajaran finansial diuji pada setiap kelompok usia; jawaban salah tidak mengubah saldo atau membatasi penggunaan.
- Mode anak, PIN, keluar mode anak, dan aplikasi dibuka ulang.
- Penghapusan akun dan dampaknya terhadap data anak.

### Pengujian keamanan

- Tidak ada service-role key, password, token, atau PIN pada APK/log.
- RLS memblokir akses lintas akun.
- Pengguna tanpa sesi tidak dapat mengakses data privat.
- Permission APK hanya yang diperlukan; `INTERNET` ada dan cleartext HTTP tidak diaktifkan.
- Signature APK tervalidasi dan cocok dengan signing key release.
- Uji transaksi ganda, request replay, perubahan ID anak, dan persetujuan misi ganda.

### Pengujian perangkat dan jaringan

- Realme C33 Android 12, satu perangkat layar kecil, dan satu perangkat Android versi lebih baru.
- Wi-Fi dan data seluler.
- DNS gagal, offline, latency tinggi, server 5xx, dan backend tidak aktif.
- Font besar, keyboard terbuka, rotasi jika didukung, status bar, dan mode gelap/terang.

## 17. Kriteria rilis

Rilis beta dapat dilakukan ketika seluruh kondisi P0 berikut lulus:

- Tidak ada blocker atau crash pada alur utama.
- Splash native bermerek berakhir ke layar yang benar dan tidak berputar tanpa batas.
- Pengguna dapat daftar, memverifikasi email, masuk, keluar, dan reset password.
- Pengguna dapat membuat anak, transaksi, misi, dan target sesuai scope rilis.
- Nilai saldo dan riwayat konsisten pada kondisi sukses maupun gagal.
- RLS teruji dengan sekurangnya dua akun keluarga.
- APK release terverifikasi, permission internet tercantum, dan signing key aman.
- Privacy policy, syarat, kontak support, checksum, dan instruksi update tersedia.
- Pengujian Realme C33 berhasil, termasuk jaringan seluler.
- Tidak ada error kritis pada beta terbatas selama periode yang ditentukan pemilik produk.

## 18. Risiko dan mitigasi

| Risiko | Dampak | Mitigasi |
|---|---|---|
| Pengguna mengira APK dari luar toko adalah aplikasi terverifikasi | Risiko kepercayaan dan keselamatan | Halaman distribusi transparan, signing konsisten, checksum, dan tidak menyuruh melewati proteksi |
| Data anak atau saldo terbuka lintas akun | Kebocoran privasi | RLS, uji akses lintas akun, review schema dan fungsi server |
| Aplikasi kehilangan internet atau backend tidak aktif | Gagal daftar dan data tidak tersimpan | Permission manifest, health checks, retry, pesan jaringan yang akurat, uji di perangkat |
| Saldo dan transaksi tidak sinkron | Catatan keuangan salah | Mutasi atomik, idempotency, dan uji request ganda |
| Splash menutupi error startup | Aplikasi tampak macet | Jangan menunggu jaringan pada native splash; tampilkan status dan retry di in-app state |
| PIN lokal dianggap sebagai kontrol keamanan utama | Akses tidak sah pada perangkat | Batasi fungsi PIN, secure storage, reauth untuk tindakan sensitif, server authorization |
| Kebijakan anak dan data belum lengkap | Risiko privasi dan distribusi | Tinjauan hukum dan publikasi privacy policy sebelum penjualan luas |

## 19. Pertanyaan terbuka untuk keputusan pemilik produk

Sebelum desain dan implementasi final, pemilik produk perlu menetapkan:

1. Apakah aplikasi memakai onboarding tiga halaman, atau langsung membuka daftar/login setelah splash?
2. Bagaimana referensi tampilan yang dimaksud pengguna? Mohon sediakan screenshot atau nama aplikasi rujukan dan elemen yang disukai.
3. Apakah istilah “splash page” merujuk pada splash native, onboarding, atau halaman login? PRD ini menspesifikasikan ketiganya secara terpisah.
4. Berapa versi Android minimum dan target perangkat resmi?
5. Apakah anak hanya memakai perangkat orang tua, atau harus dapat masuk dari perangkat terpisah?
6. Apakah PIN orang tua dipertahankan? Apakah dibutuhkan PIN terpisah untuk setiap anak?
7. Apakah target, misi, dan transaksi dapat diedit atau dihapus setelah tersimpan? Bagaimana jejak auditnya?
8. Apakah notifikasi diperlukan pada MVP, dan untuk peristiwa apa?
9. Apakah produk gratis, berbayar sekali, atau berlangganan? Bagaimana refund dan support-nya?
10. Berapa lama data disimpan setelah akun dihapus?
11. Apakah aplikasi harus berfungsi offline, dan fitur apa yang boleh dipakai tanpa jaringan?
12. Siapa pengelola privacy policy, alamat support, dan proses permintaan penghapusan data?

## 20. Status implementasi saat PRD dibuat

Repo saat ini berisi aplikasi Flutter dengan login/daftar Supabase, dashboard orang tua, profil anak, tiga saldo dompet, transaksi, misi, target tabungan, serta mode anak. Model database Supabase memiliki tabel anak, dompet, transaksi, target, dan misi dengan RLS.

PRD ini menambahkan definisi produk yang perlu dilengkapi untuk rilis: splash native dan startup states yang jelas, onboarding, reset/verifikasi email, empty/error states, privasi dan penghapusan akun, QA keamanan menyeluruh, serta desain visual yang konsisten. Build sebelumnya pernah tidak menyertakan permission `INTERNET`; pipeline rilis sekarang menambahkan dan memeriksa permission itu. Keberhasilan pipeline build sendiri bukan pengganti uji pendaftaran dan penggunaan langsung pada perangkat nyata.

---

**Dokumen ini menjadi dasar diskusi desain dan implementasi. Keputusan pada bagian 19 harus ditutup sebelum scope rilis dan desain visual dinyatakan final.**
