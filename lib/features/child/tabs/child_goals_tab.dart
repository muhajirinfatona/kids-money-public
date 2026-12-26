import 'package:flutter/material.dart';
import '../../../application/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/section_header.dart';
import '../../../domain/models/kids_money_models.dart';
import '../sheets/child_goal_deposit_sheet.dart';

/// Child Mode Tab 1: Savings goals list with milestone badges and deposit action.
class ChildGoalsTab extends StatelessWidget {
  const ChildGoalsTab({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final goals = state.selectedGoals;
    final saveBalance = state.selectedBalance.save;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        SectionHeader(
          title: 'Impianku',
          subtitle: 'Tabungan tersedia: ${AppFormat.rupiah(saveBalance)}',
          titleStyle: AppTextStyles.sectionTitle,
        ),
        const SizedBox(height: 14),
        if (goals.isEmpty)
          const EmptyState(
            icon: Icons.flag_rounded,
            title: 'Belum Ada Impian',
            subtitle:
                'Yuk ajak Orang Tua untuk menambahkan target impian pertamamu!',
          )
        else
          ...goals.map(
            (goal) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _GoalCard(
                goal: goal,
                onDeposit: () => showChildGoalDepositSheet(
                  context,
                  state,
                  initialGoal: goal,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.goal,
    required this.onDeposit,
  });

  final SavingsGoal goal;
  final VoidCallback onDeposit;

  @override
  Widget build(BuildContext context) {
    final milestone = _milestoneFor(goal);
    final pct = (goal.progress * 100).round();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.childCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: goal.isCompleted
              ? AppColors.success.withValues(alpha: 0.45)
              : AppColors.parentBorder,
          width: goal.isCompleted ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: goal.isCompleted
                      ? AppColors.successBg
                      : AppColors.brandAccentSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(goal.icon, style: const TextStyle(fontSize: 24)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal.title,
                      style: AppTextStyles.sectionTitle.copyWith(
                        color: AppColors.childTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: milestone.bg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        milestone.label,
                        style: AppTextStyles.labelPill.copyWith(
                          fontWeight: FontWeight.w600,
                          color: milestone.fg,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$pct%',
                style: AppTextStyles.amountLarge.copyWith(
                  fontSize: 18,
                  color: goal.isCompleted
                      ? AppColors.success
                      : AppColors.brandAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: goal.progress,
              minHeight: 10,
              backgroundColor: AppColors.parentSurfaceSubtle,
              color: goal.isCompleted
                  ? AppColors.success
                  : AppColors.brandPrimaryBright,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Terkumpul: ${AppFormat.rupiah(goal.current)}',
                style: AppTextStyles.amountSmall.copyWith(
                  color: AppColors.childTextPrimary,
                ),
              ),
              Text(
                'Target: ${AppFormat.rupiah(goal.target)}',
                style: AppTextStyles.caption,
              ),
            ],
          ),
          if (!goal.isCompleted) ...[
            const SizedBox(height: 6),
            Text(
              'Tinggal ${AppFormat.rupiah(goal.remaining)} lagi untuk tercapai!',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.brandPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onDeposit,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Tambah ke Impian'),
              ),
            ),
          ] else ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.successBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.celebration_rounded,
                      color: AppColors.success, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Selamat! Impianmu sudah tercapai!',
                    style: AppTextStyles.amountSmall.copyWith(
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  ({String label, Color bg, Color fg}) _milestoneFor(SavingsGoal goal) {
    if (goal.isCompleted) {
      return (
        label: 'Tercapai!',
        bg: AppColors.successBg,
        fg: AppColors.success,
      );
    }
    if (goal.progress >= 0.75) {
      return (
        label: 'Hampir Sampai!',
        bg: AppColors.brandPrimarySoft,
        fg: AppColors.brandPrimary,
      );
    }
    if (goal.progress >= 0.45) {
      return (
        label: 'Setengah Jalan!',
        bg: AppColors.brandAccentSoft,
        fg: AppColors.warning,
      );
    }
    return (
      label: 'Baru Mulai',
      bg: AppColors.saveBg,
      fg: AppColors.saveFg,
    );
  }
}
