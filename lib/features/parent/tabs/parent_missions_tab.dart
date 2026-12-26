import 'package:flutter/material.dart';
import '../../../application/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/wallet_badge.dart';
import '../../../domain/models/kids_money_models.dart';
import '../sheets/create_mission_sheet.dart';

enum _MissionSegment { waiting, active, completed }

/// Parent Mode Misi tab: segmented filter (Menunggu / Berjalan / Selesai),
/// inline approve/reject actions (48dp height), and "+ Buat Misi" CTA.
class ParentMissionsTab extends StatefulWidget {
  const ParentMissionsTab({super.key});

  @override
  State<ParentMissionsTab> createState() => _ParentMissionsTabState();
}

class _ParentMissionsTabState extends State<ParentMissionsTab> {
  _MissionSegment _segment = _MissionSegment.waiting;

  String _childNameFor(AppState state, String childId) {
    for (final c in state.children) {
      if (c.id == childId) return '${c.avatar} ${c.name}';
    }
    return state.selectedChild.name;
  }

  Future<void> _handleApprove(AppState state, MoneyTask task) async {
    await state.approveMission(task.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Misi "${task.title}" disetujui! Hadiah ${AppFormat.rupiah(task.reward)} masuk ke ${task.targetWallet.label}.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _handleReject(AppState state, MoneyTask task) async {
    await state.rejectMission(task.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Misi "${task.title}" ditolak.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final waitingTasks = state.tasks
        .where((t) => t.status == TaskStatus.waitingApproval)
        .toList();
    final activeTasks =
        state.selectedTasks.where((t) => t.status == TaskStatus.active).toList();
    final doneTasks = state.selectedTasks
        .where(
          (t) =>
              t.status == TaskStatus.completed ||
              t.status == TaskStatus.rejected,
        )
        .toList();

    final displayed = switch (_segment) {
      _MissionSegment.waiting => waitingTasks,
      _MissionSegment.active => activeTasks,
      _MissionSegment.completed => doneTasks,
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        SectionHeader(
          title: 'Misi & Hadiah',
          subtitle: 'Beri apresiasi atas kebiasaan baik anak',
          trailing: FilledButton.icon(
            onPressed: () => showCreateMissionSheet(context),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('+ Buat Misi'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(48, 48),
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
          ),
        ),
        const SizedBox(height: 14),
        SegmentedButton<_MissionSegment>(
          segments: [
            ButtonSegment(
              value: _MissionSegment.waiting,
              label: Text('Menunggu (${waitingTasks.length})'),
            ),
            const ButtonSegment(
              value: _MissionSegment.active,
              label: Text('Berjalan'),
            ),
            const ButtonSegment(
              value: _MissionSegment.completed,
              label: Text('Selesai'),
            ),
          ],
          selected: {_segment},
          onSelectionChanged: (sel) => setState(() => _segment = sel.first),
          showSelectedIcon: false,
        ),
        const SizedBox(height: 16),
        if (displayed.isEmpty)
          EmptyState(
            icon: Icons.flag_rounded,
            title: switch (_segment) {
              _MissionSegment.waiting => 'Belum ada misi menunggu persetujuan',
              _MissionSegment.active => 'Belum ada misi berjalan',
              _MissionSegment.completed => 'Belum ada misi selesai',
            },
            subtitle: switch (_segment) {
              _MissionSegment.waiting =>
                'Jika anak menandai misi selesai, laporannya akan muncul di sini.',
              _MissionSegment.active =>
                'Buat misi baru agar anak semangat menabung dan membantu di rumah.',
              _MissionSegment.completed =>
                'Misi yang sudah disetujui atau ditolak akan tercatat di sini.',
            },
            actionLabel: '+ Buat Misi',
            onAction: () => showCreateMissionSheet(context),
          )
        else
          ...displayed.map((task) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _MissionCard(
                task: task,
                childLabel: _segment == _MissionSegment.waiting
                    ? _childNameFor(state, task.childId)
                    : null,
                onApprove: task.isWaitingApproval
                    ? () => _handleApprove(state, task)
                    : null,
                onReject: task.isWaitingApproval
                    ? () => _handleReject(state, task)
                    : null,
              ),
            );
          }),
      ],
    );
  }
}

class _MissionCard extends StatelessWidget {
  const _MissionCard({
    required this.task,
    this.childLabel,
    this.onApprove,
    this.onReject,
  });

  final MoneyTask task;
  final String? childLabel;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;

  @override
  Widget build(BuildContext context) {
    final (statusLabel, statusBg, statusFg) = switch (task.status) {
      TaskStatus.waitingApproval => (
          'Menunggu',
          AppColors.warningBg,
          AppColors.warning,
        ),
      TaskStatus.active => (
          'Berjalan',
          AppColors.brandPrimarySoft,
          AppColors.brandPrimary,
        ),
      TaskStatus.completed => (
          'Disetujui',
          AppColors.successBg,
          AppColors.success,
        ),
      TaskStatus.rejected => (
          'Ditolak',
          AppColors.dangerBg,
          AppColors.danger,
        ),
    };

    return AppCard(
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
                    if (childLabel != null) ...[
                      Text(childLabel!, style: AppTextStyles.caption),
                      const SizedBox(height: 2),
                    ],
                    Text(task.title, style: AppTextStyles.title),
                    if (task.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(task.description, style: AppTextStyles.body),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: statusFg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              WalletBadge(wallet: task.targetWallet, compact: true),
              const Spacer(),
              Text(
                'Hadiah: ',
                style: AppTextStyles.caption,
              ),
              Text(
                AppFormat.rupiah(task.reward),
                style: AppTextStyles.amountSmall.copyWith(
                  color: AppColors.brandPrimary,
                ),
              ),
            ],
          ),
          if (task.isWaitingApproval &&
              onApprove != null &&
              onReject != null) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onReject,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      foregroundColor: AppColors.danger,
                      side: BorderSide(
                        color: AppColors.danger.withValues(alpha: 0.4),
                      ),
                    ),
                    child: const Text('Tolak'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: onApprove,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      backgroundColor: AppColors.success,
                    ),
                    child: const Text('Setujui'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
