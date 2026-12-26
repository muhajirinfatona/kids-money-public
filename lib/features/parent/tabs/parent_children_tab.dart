import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../application/app_state.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/figma_avatar.dart';
import '../../../core/widgets/section_header.dart';
import '../sheets/parent_settings_sheet.dart';
import '../sheets/privacy_help_sheet.dart';

/// Tab Profil & Pengaturan Aplikasi untuk Orang Tua.
class ParentChildrenTab extends StatelessWidget {
  const ParentChildrenTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final settings = state.settings;
    final email = SupabaseConfig.isConfigured
        ? Supabase.instance.client.auth.currentUser?.email
        : null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        const SectionHeader(title: 'Profil & Pengaturan'),
        const SizedBox(height: 12),
        AppCard(
          child: Row(
            children: [
              FigmaAvatar(
                avatar: 'neutral',
                name: state.parentDisplayName,
                size: 48,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.parentDisplayName,
                      style: AppTextStyles.title,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      email ?? (state.isDemoMode ? 'Mode Demo' : 'Orang Tua'),
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.brandPrimarySoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.lock_outline_rounded,
                      color: AppColors.brandPrimary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text('PIN Orang Tua Aktif', style: AppTextStyles.title),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: settings.autoSplitIncome,
                onChanged: (val) => state.updateSettings(autoSplitIncome: val),
                title: const Text('Bagi Otomatis Pemasukan'),
                subtitle: Text(
                  '${settings.spendRatio}% Jajan • ${settings.saveRatio}% Tabungan • ${settings.shareRatio}% Berbagi',
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: settings.requireApprovalForSpend,
                onChanged: (val) =>
                    state.updateSettings(requireApprovalForSpend: val),
                title: const Text('Persetujuan Belanja Anak'),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => showParentSettingsSheet(context),
                  icon: const Icon(Icons.tune_rounded, size: 18),
                  label: const Text('Ubah PIN & pengaturan keluarga'),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => showPrivacyPolicySheet(context),
                      icon: const Icon(Icons.privacy_tip_outlined, size: 18),
                      label: const Text('Privasi'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => showHelpFaqSheet(
                        context,
                        onRequestDeleteAccount: () async {
                          await state.signOut(
                            onRemoteSignOut: SupabaseConfig.isConfigured
                                ? () => Supabase.instance.client.auth.signOut()
                                : null,
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Permintaan penghapusan akun dicatat dan sesi telah dikeluarkan.',
                                ),
                              ),
                            );
                          }
                        },
                      ),
                      icon: const Icon(Icons.help_outline_rounded, size: 18),
                      label: const Text('Bantuan'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await state.signOut(
                      onRemoteSignOut: SupabaseConfig.isConfigured
                          ? () => Supabase.instance.client.auth.signOut()
                          : null,
                    );
                  },
                  icon: const Icon(
                    Icons.logout_rounded,
                    size: 18,
                    color: AppColors.danger,
                  ),
                  label: Text(
                    state.isDemoMode ? 'Keluar Mode Demo' : 'Keluar Akun',
                    style: const TextStyle(color: AppColors.danger),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.dangerBg),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
