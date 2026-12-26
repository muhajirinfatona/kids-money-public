import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import 'sheet_container.dart';

Future<void> showPrivacyPolicySheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const ParentSheetContainer(
      title: 'Kebijakan privasi & syarat',
      subtitle: 'Ringkasan pengelolaan data keluarga di Kids Money',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _InfoBlock(
            title: 'Data yang dikumpulkan',
            body:
                'Kids Money hanya menyimpan email akun orang tua, nama profil anak, kelompok usia, saldo dompet, riwayat transaksi, target tabungan, dan misi yang Anda catat.',
          ),
          SizedBox(height: 14),
          _InfoBlock(
            title: 'Bukan aplikasi bank',
            body:
                'Kids Money adalah alat pencatatan dan edukasi keluarga. Aplikasi tidak menyimpan uang sungguhan, tidak terhubung ke rekening bank, dan tidak memproses pembayaran digital.',
          ),
          SizedBox(height: 14),
          _InfoBlock(
            title: 'Keamanan & isolasi keluarga',
            body:
                'Setiap data keluarga terisolasi dengan autentikasi dan Row Level Security (RLS). Anak tidak dapat mengubah saldo, menghapus profil, atau menyetujui imbalan misi sendiri.',
          ),
          SizedBox(height: 14),
          _InfoBlock(
            title: 'Penghapusan akun & dukungan',
            body:
                'Anda dapat meminta penghapusan akun dan seluruh data anak melalui menu Pengaturan atau menghubungi dukungan resmi Kids Money.',
          ),
        ],
      ),
    ),
  );
}

Future<void> showHelpFaqSheet(
  BuildContext context, {
  Future<void> Function()? onRequestDeleteAccount,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetCtx) => ParentSheetContainer(
      title: 'Bantuan & akun',
      subtitle: 'Panduan singkat penggunaan Kids Money',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _InfoBlock(
            title: 'Cara mendaftar & verifikasi email',
            body:
                'Daftar menggunakan email orang tua dan kata sandi minimal 6 karakter. Jika verifikasi email aktif, buka tautan pada kotak masuk atau folder spam sebelum masuk.',
          ),
          const SizedBox(height: 14),
          const _InfoBlock(
            title: 'Koneksi bermasalah',
            body:
                'Pastikan Wi-Fi atau data seluler aktif. Pencatatan saldo membutuhkan koneksi internet agar data tersimpan aman di server.',
          ),
          const SizedBox(height: 14),
          const _InfoBlock(
            title: 'Tentang PIN orang tua',
            body:
                'PIN lokal membantu menjaga agar anak tidak masuk ke Mode Orang Tua di perangkat yang sama. Jangan gunakan PIN yang mudah ditebak.',
          ),
          if (onRequestDeleteAccount != null) ...[
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: sheetCtx,
                    builder: (dlgCtx) => AlertDialog(
                      title: const Text('Hapus akun & data keluarga'),
                      content: const Text(
                        'Semua profil anak, riwayat transaksi, target tabungan, dan misi akan dihapus permanen. Tindakan ini tidak dapat dibatalkan.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(dlgCtx).pop(false),
                          child: const Text('Batal'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.of(dlgCtx).pop(true),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.danger,
                          ),
                          child: const Text('Ya, hapus data'),
                        ),
                      ],
                    ),
                  );
                  if (confirmed == true) {
                    if (sheetCtx.mounted) {
                      Navigator.of(sheetCtx).pop();
                    }
                    await onRequestDeleteAccount();
                  }
                },
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.danger,
                  size: 18,
                ),
                label: const Text(
                  'Ajukan penghapusan akun & data',
                  style: TextStyle(color: AppColors.danger),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.dangerBg),
                ),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

class _InfoBlock extends StatelessWidget {
  const _InfoBlock({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.title),
        const SizedBox(height: 4),
        Text(
          body,
          style: AppTextStyles.body.copyWith(
            color: AppColors.parentTextSecondary,
          ),
        ),
      ],
    );
  }
}
