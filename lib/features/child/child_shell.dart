import 'package:flutter/material.dart';
import '../../application/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/figma_avatar.dart';
import '../../core/widgets/pin_dialog.dart';
import 'tabs/child_ai_helper_tab.dart';
import 'tabs/child_goals_tab.dart';
import 'tabs/child_missions_tab.dart';
import 'tabs/child_wallet_tab.dart';

/// Root shell for Child Mode ("Hangat & Seru", ages 5-12).
class ChildShell extends StatelessWidget {
  const ChildShell({super.key, this.state});

  final AppState? state;

  static const _tabs = [
    (
      label: 'Dompetku',
      icon: Icons.account_balance_wallet_outlined,
      activeIcon: Icons.account_balance_wallet_rounded,
    ),
    (
      label: 'Impianku',
      icon: Icons.flag_outlined,
      activeIcon: Icons.flag_rounded,
    ),
    (
      label: 'Misiku',
      icon: Icons.bolt_outlined,
      activeIcon: Icons.bolt_rounded,
    ),
    (
      label: 'Teman AI',
      icon: Icons.psychology_alt_outlined,
      activeIcon: Icons.psychology_alt_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final appState = state ?? AppScope.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final currentTab = appState.childTab.clamp(0, _tabs.length - 1);

    return Scaffold(
      backgroundColor: AppColors.childBg,
      body: Column(
        children: [
          _ChildHeader(
            state: appState,
            onParentModeTap: () async {
              final verified = await showParentPinDialog(context, appState);
              if (verified) {
                appState.enterParentMode();
              }
            },
            onCanIBuyTap: () => appState.selectChildTab(3),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: disableAnimations
                  ? Duration.zero
                  : const Duration(milliseconds: 250),
              child: KeyedSubtree(
                key: ValueKey<int>(currentTab),
                child: _buildTab(currentTab, appState),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _ChildBottomNav(
        currentIndex: currentTab,
        onTap: appState.selectChildTab,
      ),
    );
  }

  Widget _buildTab(int index, AppState appState) {
    return switch (index) {
      0 => ChildWalletTab(state: appState),
      1 => ChildGoalsTab(state: appState),
      2 => ChildMissionsTab(state: appState),
      _ => ChildAiHelperTab(state: appState),
    };
  }
}

class _ChildHeader extends StatelessWidget {
  const _ChildHeader({
    required this.state,
    required this.onParentModeTap,
    required this.onCanIBuyTap,
  });

  final AppState state;
  final VoidCallback onParentModeTap;
  final VoidCallback onCanIBuyTap;

  @override
  Widget build(BuildContext context) {
    final child = state.selectedChild;
    final balance = state.selectedBalance;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.childHeaderStart,
            AppColors.childHeaderEnd,
          ],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
          child: Column(
            children: [
              Row(
                children: [
                  FigmaAvatar(
                    avatar: child.avatar,
                    name: child.name,
                    size: 48,
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.brandPrimary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          child.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.sectionTitle.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Mode anak',
                          style: AppTextStyles.caption.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Semantics(
                    label: 'Kembali ke Mode Orang Tua',
                    button: true,
                    child: Material(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(999),
                      child: InkWell(
                        onTap: onParentModeTap,
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          constraints: const BoxConstraints(
                            minHeight: 48,
                            minWidth: 48,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.lock_outline_rounded,
                                size: 18,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Orang Tua',
                                style: AppTextStyles.caption.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.childCard,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Uangku',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.childTextSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            AppFormat.rupiah(balance.total),
                            style: AppTextStyles.amountHero.copyWith(
                              color: AppColors.childTextPrimary,
                              fontSize: 22,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Material(
                      color: AppColors.brandAccentSoft,
                      borderRadius: BorderRadius.circular(999),
                      child: InkWell(
                        onTap: onCanIBuyTap,
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          constraints: const BoxConstraints(
                            minHeight: 48,
                            minWidth: 48,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: const Color(0xFFFCD34D),
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.psychology_alt_rounded,
                                size: 18,
                                color: AppColors.brandAccent,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Boleh Beli?',
                                style: AppTextStyles.amountSmall.copyWith(
                                  color: AppColors.warning,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChildBottomNav extends StatelessWidget {
  const _ChildBottomNav({
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.childCard,
        border: Border(top: BorderSide(color: AppColors.parentBorder)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Row(
            children: List.generate(ChildShell._tabs.length, (index) {
              final item = ChildShell._tabs[index];
              final isActive = index == currentIndex;
              return Expanded(
                child: InkWell(
                  onTap: () => onTap(index),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 52),
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isActive
                                ? AppColors.brandPrimarySoft
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Icon(
                            isActive ? item.activeIcon : item.icon,
                            size: 22,
                            color: isActive
                                ? AppColors.brandPrimary
                                : AppColors.parentTextMuted,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption.copyWith(
                            fontWeight:
                                isActive ? FontWeight.w600 : FontWeight.w500,
                            color: isActive
                                ? AppColors.brandPrimary
                                : AppColors.parentTextMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
