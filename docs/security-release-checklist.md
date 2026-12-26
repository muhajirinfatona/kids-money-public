# Kids Money — Checklist Keamanan Release APK

Sebelum APK dijual melalui Lynk.id:

- Build harus memakai release signing key, bukan debug key.
- File `.jks`, `key.properties`, password, dan alias tidak boleh masuk Git.
- APK hanya boleh meminta permission yang benar-benar diperlukan.
- Endpoint backend harus menggunakan HTTPS.
- APK tidak boleh berisi Supabase `service_role` key.
- Periksa APK dengan `apksigner verify --verbose app-release.apk`.
- Simpan SHA-256 APK untuk membantu customer memverifikasi file asli.
- Uji install, login, logout, transaksi income, transaksi expense, misi, dan target pada perangkat Android bersih.
- Jangan meminta customer mematikan Google Play Protect.
- Sediakan Privacy Policy, Terms/Refund Policy, email support, dan petunjuk update.
- Gunakan signing key yang sama untuk semua update agar Android menerima pembaruan.

Build direct-sale memakai APK. AAB hanya dibutuhkan jika aplikasi nanti didistribusikan melalui Google Play atau marketplace yang mewajibkannya.
