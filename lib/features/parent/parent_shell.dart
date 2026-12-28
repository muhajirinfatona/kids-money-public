import 'package:flutter/material.dart';
import '../../application/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_avatar.dart';
import 'sheets/add_child_sheet.dart';
import 'tabs/parent_children_tab.dart';
import 'tabs/parent_dashboard_tab.dart';
import 'tabs/parent_missions_tab.dart';
import 'tabs/parent_reports_tab.dart';
import 'tabs/parent_transactions_tab.dart';

/// Main shell for Parent Mode ("Tenang & Terkendali") with header,
/// quick child switcher pill bar, AnimatedSwitcher body, and 5-tab NavigationBar.
class ParentShell extends StatelessWidget {
  const ParentShell({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final pendingCount = state.totalWaitingApprovalCount;

    final tabs = <Widget>[
      const ParentDashboardTab(key: ValueKey('parent_tab_0')),
      const ParentTransactionsTab(key: ValueKey('parent_tab_1')),
      const ParentMissionsTab(key: ValueKey('parent_tab_2')),
      const ParentReportsTab(key: ValueKey('parent_tab_3')),
      const ParentChildrenTab(key: ValueKey('parent_tab_4')),
    ];

    final currentTab = state.parentTab.clamp(0, tabs.length - 1);

    return Scaffold(
      backgroundColor: AppColors.parentBg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (currentTab != 4)
              _ParentTopHeader(
                onEnterChildMode: state.enterChildMode,
              ),
            Expanded(
              child: AnimatedSwitcher(
                duration: disableAnimations
                    ? Duration.zero
                    : const Duration(milliseconds: 250),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: tabs[currentTab],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentTab,
        onDestinationSelected: state.selectParentTab,
        backgroundColor: AppColors.parentSurface,
        indicatorColor: AppColors.brandPrimarySoft,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: AppColors.brandPrimary),
            label: 'Beranda',
          ),
          const NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon:
                Icon(Icons.receipt_long_rounded, color: AppColors.brandPrimary),
            label: 'Mutasi',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: pendingCount > 0,
              backgroundColor: AppColors.brandAccent,
              label: Text('$pendingCount'),
              child: const Icon(Icons.flag_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: pendingCount > 0,
              backgroundColor: AppColors.brandAccent,
              label: Text('$pendingCount'),
              child:
                  const Icon(Icons.flag_rounded, color: AppColors.brandPrimary),
            ),
            label: 'Misi',
          ),
          const NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon:
                Icon(Icons.bar_chart_rounded, color: AppColors.brandPrimary),
            label: 'Laporan',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon:
                Icon(Icons.person_rounded, color: AppColors.brandPrimary),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class _ParentTopHeader extends StatelessWidget {
  const _ParentTopHeader({
    required this.onEnterChildMode,
  });

  final VoidCallback onEnterChildMode;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final children = state.children;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.parentSurface,
        border: Border(
          bottom: BorderSide(color: AppColors.parentBorder),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FigmaAvatar(
                avatar: state.parentAvatar,
                name: state.parentDisplayName,
                size: 44,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  state.parentDisplayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.title,
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: onEnterChildMode,
                icon: const Icon(Icons.child_care_rounded, size: 18),
                label: const Text('Mode Anak'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.shareBg,
                  foregroundColor: AppColors.shareFg,
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ...children.map((child) {
                  final selected = child.id == state.selectedChildId;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      onTap: () {
                        if (selected) {
                          showAddChildSheet(context, initialChild: child);
                        } else {
                          state.selectChild(child.id);
                        }
                      },
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.brandPrimary
                              : AppColors.parentSurfaceSubtle,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: selected
                                ? AppColors.brandPrimary
                                : AppColors.parentBorder,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FigmaAvatar(
                              avatar: child.avatar,
                              name: child.name,
                              size: 24,
                              backgroundColor: selected
                                  ? Colors.white
                                  : AppColors.brandPrimarySoft,
                              foregroundColor: AppColors.brandPrimary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              child.name,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: selected
                                    ? Colors.white
                                    : AppColors.parentTextPrimary,
                              ),
                            ),
                            if (selected) ...[
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.edit_outlined,
                                size: 14,
                                color: Colors.white,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                InkWell(
                  onTap: () => showAddChildSheet(context),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.parentSurface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: AppColors.brandPrimary.withValues(alpha: 0.45),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.add_rounded,
                          size: 16,
                          color: AppColors.brandPrimary,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Tambah',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brandPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
