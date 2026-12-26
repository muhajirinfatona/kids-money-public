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
          trailing: FilledButton.icon(
            onPressed: () => showCreateMissionSheet(context),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Buat Misi'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(48, 44),
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppColors.parentSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.parentBorder),
          ),
          child: Row(
            children: [
              _SegmentPill(
                label: waitingTasks.isEmpty
                    ? 'Menunggu'
                    : 'Menunggu (${waitingTasks.length})',
                selected: _segment == _MissionSegment.waiting,
                activeColor: AppColors.spendBar,
                onTap: () => setState(() => _segment = _MissionSegment.waiting),
              ),
              _SegmentPill(
                label: 'Berjalan',
                selected: _segment == _MissionSegment.active,
                activeColor: AppColors.brandPrimary,
                onTap: () => setState(() => _segment = _MissionSegment.active),
              ),
              _SegmentPill(
                label: 'Selesai',
                selected: _segment == _MissionSegment.completed,
                activeColor: AppColors.shareBar,
                onTap: () => setState(() => _segment = _MissionSegment.completed),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (displayed.isEmpty)
          EmptyState(
            icon: Icons.flag_rounded,
            iconColor: switch (_segment) {
              _MissionSegment.waiting => AppColors.spendFg,
              _MissionSegment.active => AppColors.brandPrimary,
              _MissionSegment.completed => AppColors.shareFg,
            },
            iconBgColor: switch (_segment) {
              _MissionSegment.waiting => AppColors.spendBg,
              _MissionSegment.active => AppColors.brandPrimarySoft,
              _MissionSegment.completed => AppColors.shareBg,
            },
            title: switch (_segment) {
              _MissionSegment.waiting => 'Belum ada misi menunggu',
              _MissionSegment.active => 'Belum ada misi berjalan',
              _MissionSegment.completed => 'Belum ada misi selesai',
            },
            subtitle: switch (_segment) {
              _MissionSegment.waiting =>
                'Laporan misi dari anak akan muncul di sini.',
              _MissionSegment.active =>
                'Buat misi untuk melatih tanggung jawab anak.',
              _MissionSegment.completed =>
                'Misi yang sudah diproses tercatat di sini.',
            },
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

class _SegmentPill extends StatelessWidget {
  const _SegmentPill({
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? activeColor : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.parentTextSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
