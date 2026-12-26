import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../application/app_state.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/figma_avatar.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/wallet_badge.dart';
import '../../../domain/models/kids_money_models.dart';
import '../sheets/add_balance_sheet.dart';
import '../sheets/add_child_sheet.dart';
import '../sheets/parent_settings_sheet.dart';
import '../sheets/privacy_help_sheet.dart';

/// Parent Mode Anak tab: child profiles, 3-wallet mini pills, quick actions,
/// and PIN & family settings card.
class ParentChildrenTab extends StatelessWidget {
  const ParentChildrenTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final children = state.children;
    final settings = state.settings;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        SectionHeader(
          title: 'Daftar Anak',
          subtitle: '${children.length} profil aktif',
          trailing: FilledButton.icon(
            onPressed: () => showAddChildSheet(context),
            icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
            label: const Text('+ Tambah Anak'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(48, 48),
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (children.isEmpty)
          EmptyState(
            icon: Icons.child_care_rounded,
            title: 'Belum ada profil anak',
            subtitle: 'Tambahkan profil anak untuk mulai mengelola uang saku.',
            actionLabel: '+ Tambah Anak',
            onAction: () => showAddChildSheet(context),
          )
        else
          ...children.map((child) {
            final isSelected = child.id == state.selectedChildId;
            final balance = state.balances[child.id] ?? const WalletBalance();
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppCard(
                onTap: () => state.selectChild(child.id),
                borderColor: isSelected
                    ? AppColors.brandPrimary
                    : AppColors.parentBorder,
                color: isSelected
                    ? AppColors.brandPrimarySoft.withValues(alpha: 0.22)
                    : AppColors.parentSurface,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        FigmaAvatar(
                          avatar: child.avatar,
                          name: child.name,
                          size: 48,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      child.name,
                                      style: AppTextStyles.title,
                                    ),
                                  ),
                                  if (isSelected) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.brandPrimary,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: const Text(
                                        'Dipilih',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Usia ${child.age} tahun',
                                style: AppTextStyles.caption,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          AppFormat.rupiah(balance.total),
                          style: AppTextStyles.amountMedium.copyWith(
                            color: AppColors.brandPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: WalletType.values.map((wallet) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: WalletBadge.bgColor(wallet),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: WalletBadge.borderColor(wallet),
                            ),
                          ),
                          child: Text(
                            '${wallet.label}: ${AppFormat.compactRupiah(balance.amountFor(wallet))}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: WalletBadge.fgColor(wallet),
                              fontFeatures: AppTextStyles.tabularFigures,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              state.selectChild(child.id);
                              state.enterChildMode();
                            },
                            icon: const Icon(Icons.child_care_rounded, size: 18),
                            label: const Text('Buka Mode Anak'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () {
                              state.selectChild(child.id);
                              showAddBalanceSheet(context);
                            },
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('Tambah Saldo'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),

        const SizedBox(height: 12),
        const SectionHeader(
          title: 'Pengaturan PIN & Keluarga',
          subtitle: 'Keamanan dan aturan otomatis',
        ),
        const SizedBox(height: 10),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.brandPrimarySoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.lock_outline_rounded,
                      color: AppColors.brandPrimary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('PIN Orang Tua Aktif', style: AppTextStyles.title),
                        const SizedBox(height: 2),
                        Text(
                          'PIN default demo: 1234',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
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
                subtitle: const Text(
                  'Minta izin orang tua sebelum transaksi jajan',
                ),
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
