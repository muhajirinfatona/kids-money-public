import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../application/app_state.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/figma_avatar.dart';
import '../sheets/edit_parent_profile_sheet.dart';
import '../sheets/parent_settings_sheet.dart';
import '../sheets/privacy_help_sheet.dart';

/// Tab Profil & Pengaturan Aplikasi untuk Orang Tua (mengikuti gaya list Money Me).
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
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Profil', style: AppTextStyles.screenTitle),
            FilledButton.tonalIcon(
              onPressed: state.enterChildMode,
              icon: const Icon(Icons.child_care_rounded, size: 18),
              label: const Text('Mode Anak'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.shareBg,
                foregroundColor: AppColors.shareFg,
                minimumSize: const Size(44, 40),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        AppCard(
          onTap: () => showEditParentProfileSheet(context),
          child: Row(
            children: [
              FigmaAvatar(
                avatar: state.parentAvatar,
                name: state.parentDisplayName,
                size: 52,
              ),
              const SizedBox(width: 14),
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
              IconButton(
                onPressed: () => showEditParentProfileSheet(context),
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 20,
                  color: AppColors.brandPrimary,
                ),
                tooltip: 'Edit profil',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              SwitchListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                value: settings.autoSplitIncome,
                onChanged: (val) => state.updateSettings(autoSplitIncome: val),
                title: const Text(
                  'Bagi Otomatis Pemasukan',
                  style: AppTextStyles.body,
                ),
                subtitle: Text(
                  '${settings.spendRatio}% Jajan • ${settings.saveRatio}% Tabungan • ${settings.shareRatio}% Berbagi',
                  style: AppTextStyles.caption,
                ),
              ),
              const Divider(height: 1),
              SwitchListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                value: settings.requireApprovalForSpend,
                onChanged: (val) =>
                    state.updateSettings(requireApprovalForSpend: val),
                title: const Text(
                  'Persetujuan Belanja Anak',
                  style: AppTextStyles.body,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _SettingsMenuRow(
                icon: Icons.lock_outline_rounded,
                iconBg: AppColors.brandPrimarySoft,
                iconColor: AppColors.brandPrimary,
                title: 'PIN Orang Tua & Keluarga',
                onTap: () => showParentSettingsSheet(context),
              ),
              const Divider(height: 1),
              _SettingsMenuRow(
                icon: Icons.privacy_tip_outlined,
                iconBg: AppColors.shareBg,
                iconColor: AppColors.shareFg,
                title: 'Kebijakan Privasi & Syarat',
                onTap: () => showPrivacyPolicySheet(context),
              ),
              const Divider(height: 1),
              _SettingsMenuRow(
                icon: Icons.help_outline_rounded,
                iconBg: AppColors.spendBg,
                iconColor: AppColors.spendFg,
                title: 'Bantuan & Hapus Akun',
                onTap: () => showHelpFaqSheet(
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
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          padding: EdgeInsets.zero,
          child: _SettingsMenuRow(
            icon: Icons.logout_rounded,
            iconBg: AppColors.dangerBg,
            iconColor: AppColors.danger,
            title: state.isDemoMode ? 'Keluar Mode Demo' : 'Keluar Akun',
            titleColor: AppColors.danger,
            showChevron: false,
            onTap: () async {
              await state.signOut(
                onRemoteSignOut: SupabaseConfig.isConfigured
                    ? () => Supabase.instance.client.auth.signOut()
                    : null,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SettingsMenuRow extends StatelessWidget {
  const _SettingsMenuRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.onTap,
    this.titleColor = AppColors.parentTextPrimary,
    this.showChevron = true,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final Color titleColor;
  final bool showChevron;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w500,
                  color: titleColor,
                ),
              ),
            ),
            if (showChevron)
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.parentTextMuted,
              ),
          ],
        ),
      ),
    );
  }
}
