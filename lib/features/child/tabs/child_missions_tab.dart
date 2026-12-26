import 'package:flutter/material.dart';
import '../../../application/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/wallet_badge.dart';
import '../../../domain/models/kids_money_models.dart';

/// Child Mode Tab 2: Earning missions that the child can claim for parent approval.
class ChildMissionsTab extends StatelessWidget {
  const ChildMissionsTab({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final tasks = state.selectedTasks;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        const SectionHeader(
          title: 'Misiku',
          subtitle: 'Selesaikan misi untuk mendapatkan hadiah uang!',
          titleStyle: AppTextStyles.sectionTitle,
        ),
        const SizedBox(height: 14),
        if (tasks.isEmpty)
          const EmptyState(
            icon: Icons.bolt_rounded,
            title: 'Belum Ada Misi',
            subtitle:
                'Minta Orang Tua membuatkan misi seru supaya kamu bisa dapat hadiah!',
          )
        else
          ...tasks.map(
            (task) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _MissionCard(
                task: task,
                onClaim: () async {
                  await state.submitMissionForApproval(task.id);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Klaim dikirim! Menunggu persetujuan Orang Tua',
                      ),
                      backgroundColor: AppColors.brandPrimary,
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

class _MissionCard extends StatelessWidget {
  const _MissionCard({
    required this.task,
    required this.onClaim,
  });

  final MoneyTask task;
  final VoidCallback onClaim;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.childCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: task.isCompleted
              ? AppColors.success.withValues(alpha: 0.4)
              : AppColors.parentBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: AppTextStyles.title.copyWith(
                        fontSize: 16,
                        color: AppColors.childTextPrimary,
                      ),
                    ),
                    if (task.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(task.description, style: AppTextStyles.body),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.successBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '+${AppFormat.rupiah(task.reward)}',
                  style: AppTextStyles.amountSmall.copyWith(
                    color: AppColors.success,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              WalletBadge(wallet: task.targetWallet, compact: true),
              const SizedBox(width: 8),
              Text(
                'Masuk ke ${task.targetWallet.label}',
                style: AppTextStyles.caption,
              ),
            ],
          ),
          if (task.reviewNote != null && task.reviewNote!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.parentSurfaceSubtle,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Catatan Orang Tua: ${task.reviewNote}',
                style: AppTextStyles.caption,
              ),
            ),
          ],
          const SizedBox(height: 14),
          _buildActionArea(),
        ],
      ),
    );
  }

  Widget _buildActionArea() {
    switch (task.status) {
      case TaskStatus.active:
        return SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onClaim,
            icon: const Icon(Icons.task_alt_rounded),
            label: const Text('Klaim Selesai'),
          ),
        );
      case TaskStatus.waitingApproval:
        return _StatusPill(
          label: 'Menunggu Orang Tua',
          icon: Icons.hourglass_top_rounded,
          bg: AppColors.warningBg,
          fg: AppColors.warning,
        );
      case TaskStatus.completed:
        return _StatusPill(
          label: 'Selesai!',
          icon: Icons.check_circle_rounded,
          bg: AppColors.successBg,
          fg: AppColors.success,
        );
      case TaskStatus.rejected:
        return _StatusPill(
          label: 'Perlu Diulang',
          icon: Icons.refresh_rounded,
          bg: AppColors.dangerBg,
          fg: AppColors.danger,
        );
    }
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.icon,
    required this.bg,
    required this.fg,
  });

  final String label;
  final IconData icon;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 48,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 8),
          Text(
            label,
            style: AppTextStyles.body.copyWith(
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
