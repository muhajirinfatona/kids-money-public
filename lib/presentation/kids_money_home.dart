import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../application/app_state.dart';
import '../domain/models/kids_money_models.dart';

class MoneyUiColors {
  static const forest900 = Color(0xFF0F2E21);
  static const forest700 = Color(0xFF1B4F39);
  static const forest600 = Color(0xFF23664A);
  static const forest100 = Color(0xFFDCECE4);
  static const forest50 = Color(0xFFF1F7F4);
  static const cream50 = Color(0xFFFCFBF7);
  static const cream100 = Color(0xFFF6F3EA);
  static const cream200 = Color(0xFFECE6D6);
  static const honey700 = Color(0xFF9B6B00);
  static const honey500 = Color(0xFFF0B429);
  static const honey100 = Color(0xFFFFF4CC);
  static const coral600 = Color(0xFFC94629);
  static const coral100 = Color(0xFFFFE0D8);
  static const coral50 = Color(0xFFFFF1EE);
  static const muted = Color(0xFF64748B);
}

String _rupiah(int value) =>
    'Rp${value.toString().replaceAllMapped(RegExp(r'(?<=\d)(?=(\d{3})+$)'), (_) => '.')}';

class KidsMoneyHome extends StatefulWidget {
  const KidsMoneyHome({required this.state, super.key});
  final AppState state;

  @override
  State<KidsMoneyHome> createState() => _KidsMoneyHomeState();
}

class _KidsMoneyHomeState extends State<KidsMoneyHome> {
  static const _avatarOptions = <String>[
    'girl_happy', 'boy_happy', 'girl_cute', 'boy_cool', 'kid_person', 'kid_girl_person',
  ];
  int _tab = 0;
  AppState get state => widget.state;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: state,
        builder: (context, _) => state.mode == UserMode.child
            ? _buildChildMode()
            : _buildParentMode(),
      );

  Widget _buildParentMode() {
    final pending = (state.tasks[state.selectedChildId] ?? const <MoneyTask>[])
        .where((task) => task.status == TaskStatus.waitingApproval)
        .length;
    final pages = <Widget Function()>[
      _dashboard,
      _wallets,
      _missions,
      _goals,
      _account,
    ];
    return Scaffold(
      backgroundColor: MoneyUiColors.cream50,
      appBar: AppBar(
        backgroundColor: MoneyUiColors.cream50,
        foregroundColor: MoneyUiColors.forest900,
        elevation: 0,
        titleSpacing: 20,
        title: Row(children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: MoneyUiColors.forest700,
              borderRadius: BorderRadius.circular(13),
            ),
            padding: const EdgeInsets.all(6),
            child: Image.asset(
              'assets/branding/kids_money_logo.png',
              fit: BoxFit.contain,
              semanticLabel: 'Logo Kids Money',
            ),
          ),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Halo, ${_parentName()}',
                style: const TextStyle(fontSize: 11, color: MoneyUiColors.muted)),
            const Text('Kids Money',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          ]),
        ]),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: ActionChip(
              avatar: const Icon(Icons.child_care_rounded,
                  size: 17, color: MoneyUiColors.honey700),
              label: const Text('Mode Anak'),
              backgroundColor: MoneyUiColors.honey100,
              side: const BorderSide(color: MoneyUiColors.honey500),
              labelStyle: const TextStyle(
                  color: MoneyUiColors.honey700, fontWeight: FontWeight.w700),
              onPressed: state.enterChildMode,
            ),
          ),
        ],
      ),
      body: state.children.isEmpty
          ? _noChildren()
          : IndexedStack(index: _tab, children: pages.map((page) => page()).toList()),
      bottomNavigationBar: _htmlBottomNavigation(pending),
    );
  }

  Widget _htmlBottomNavigation(int pending) {
    final items = <({IconData icon, String label})>[
      (icon: Icons.home_rounded, label: 'Beranda'),
      (icon: Icons.account_balance_wallet_outlined, label: 'Dompet'),
      (icon: Icons.task_alt_rounded, label: 'Misi'),
      (icon: Icons.flag_outlined, label: 'Target'),
      (icon: Icons.person_outline_rounded, label: 'Akun'),
    ];
    return SafeArea(
      top: false,
      child: Container(
        height: 72,
        padding: const EdgeInsets.fromLTRB(8, 5, 8, 7),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.97),
          border: const Border(top: BorderSide(color: MoneyUiColors.cream200)),
          boxShadow: [BoxShadow(color: MoneyUiColors.forest900.withOpacity(.06), blurRadius: 12, offset: const Offset(0, -3))],
        ),
        child: Row(
          children: List.generate(items.length, (index) {
            final active = _tab == index;
            final item = items[index];
            return Expanded(
              child: InkWell(
                onTap: () => setState(() => _tab = index),
                borderRadius: BorderRadius.circular(18),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 58,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: active ? MoneyUiColors.forest100 : Colors.transparent,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Icon(item.icon, size: 25, color: active ? MoneyUiColors.forest700 : MoneyUiColors.forest900.withOpacity(.52)),
                          if (index == 2 && pending > 0)
                            Positioned(right: -7, top: -5, child: Container(width: 16, height: 16, alignment: Alignment.center, decoration: const BoxDecoration(color: MoneyUiColors.coral600, shape: BoxShape.circle), child: Text('$pending', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900)))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(item.label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: active ? MoneyUiColors.forest700 : MoneyUiColors.forest900.withOpacity(.45))),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _noChildren() => RefreshIndicator(
        onRefresh: state.load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(26),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: MoneyUiColors.cream200),
              ),
              child: Column(children: [
                Container(
                  width: 86,
                  height: 86,
                  decoration: BoxDecoration(
                    color: MoneyUiColors.forest100,
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: const Icon(Icons.child_care_rounded,
                      color: MoneyUiColors.forest700, size: 46),
                ),
                const SizedBox(height: 18),
                const Text('Mulai dengan profil anak',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: MoneyUiColors.forest900,
                        fontSize: 21,
                        fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                const Text(
                  'Tambahkan profil anak terlebih dahulu. Setelah itu kamu bisa mencatat uang saku, membuat misi, dan menetapkan target tabungan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: MoneyUiColors.muted, height: 1.5, fontSize: 13),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton.icon(
                    onPressed: _addChild,
                    icon: const Icon(Icons.person_add_alt_1_rounded),
                    label: const Text('Tambah profil anak'),
                  ),
                ),
                if (state.error != null) ...[
                  const SizedBox(height: 12),
                  Text(state.error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: MoneyUiColors.coral600)),
                  TextButton.icon(
                    onPressed: state.load,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Coba muat ulang'),
                  ),
                ],
              ]),
            ),
          ],
        ),
      );

  String _parentName() {
    final email = state.auth?.currentUser?.email;
    if (email == null || email.isEmpty) return 'Orang Tua';
    final name = email.split('@').first.replaceAll(RegExp(r'[._-]+'), ' ').trim();
    return name.isEmpty ? 'Orang Tua' : name;
  }

  Widget _pageList(List<Widget> children) => RefreshIndicator(
        color: MoneyUiColors.forest700,
        onRefresh: state.load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
          children: children,
        ),
      );

  Widget _childSwitcher() => SizedBox(
        height: 50,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            ...state.children.map((child) {
              final selected = child.id == state.selectedChildId;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  avatar: CircleAvatar(
                    backgroundColor: selected ? Colors.white : MoneyUiColors.forest100,
                    child: Text(child.avatar, style: const TextStyle(fontSize: 16)),
                  ),
                  label: Text(child.name),
                  selected: selected,
                  onSelected: (_) => state.selectChild(child.id),
                  selectedColor: MoneyUiColors.forest700,
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                      color: selected ? Colors.white : MoneyUiColors.forest900,
                      fontWeight: FontWeight.w700),
                  side: BorderSide(
                    color: selected
                        ? MoneyUiColors.forest700
                        : MoneyUiColors.cream200,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
              );
            }),
            ActionChip(
              avatar: const Icon(Icons.add_rounded, size: 17),
              label: const Text('Tambah Anak'),
              onPressed: _addChild,
            ),
          ],
        ),
      );

  Widget _dashboard() {
    final child = state.selectedChild;
    final balance = state.selectedBalance;
    final transactions = state.transactions[state.selectedChildId] ?? const <MoneyTransaction>[];
    final pending = (state.tasks[state.selectedChildId] ?? const <MoneyTask>[])
        .where((task) => task.status == TaskStatus.waitingApproval)
        .toList();
    return _pageList([
      _childSwitcher(),
      const SizedBox(height: 18),
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ringkasan keluarga',
                  style: TextStyle(
                    fontSize: 22,
                    height: 1.1,
                    fontWeight: FontWeight.w900,
                    color: MoneyUiColors.forest900,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Pantau kebiasaan uang ${child.name} dengan tenang.',
                  style: const TextStyle(
                    color: MoneyUiColors.muted,
                    fontSize: 12.5,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: MoneyUiColors.forest50,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: MoneyUiColors.forest100),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.shield_outlined,
                    size: 14, color: MoneyUiColors.forest700),
                SizedBox(width: 4),
                Text(
                  'Aman',
                  style: TextStyle(
                    fontSize: 10,
                    color: MoneyUiColors.forest700,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
      _balanceHero(child.name, child.avatar, balance, photoPath: child.photoPath),
      const SizedBox(height: 16),
      Row(children: [
        _quickAction(Icons.swap_vert_rounded, 'Catat Uang', MoneyUiColors.forest100,
            MoneyUiColors.forest700, _addTransaction),
        const SizedBox(width: 9),
        _quickAction(Icons.star_rounded, 'Buat Misi', MoneyUiColors.honey100,
            MoneyUiColors.honey700, _addMission),
        const SizedBox(width: 9),
        _quickAction(Icons.flag_rounded, 'Target Baru', MoneyUiColors.coral50,
            MoneyUiColors.coral600, _addGoal),
      ]),
      if (pending.isNotEmpty) ...[
        const SizedBox(height: 18),
        _pendingCard(pending.first),
      ],
      const SizedBox(height: 20),
      _sectionHeader('Transaksi terbaru', onTap: () => setState(() => _tab = 1)),
      const SizedBox(height: 6),
      if (transactions.isEmpty)
        _empty('Belum ada transaksi untuk ${child.name}.')
      else
        ...transactions.take(4).map(_transactionTile),
      if (state.loading) const Padding(
        padding: EdgeInsets.all(20),
        child: Center(child: CircularProgressIndicator()),
      ),
      if (state.error != null) _errorCard(state.error!, state.load),
    ]);
  }

  Widget _balanceHero(String name, String avatar, WalletBalance balance, {String? photoPath}) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: MoneyUiColors.forest700,
          borderRadius: BorderRadius.circular(26),
          boxShadow: [BoxShadow(
              color: MoneyUiColors.forest900.withOpacity(.14),
              blurRadius: 18,
              offset: const Offset(0, 7))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            _avatarPreview(avatar: avatar, photoPath: photoPath, size: 44),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Total saldo $name',
                  style: const TextStyle(color: MoneyUiColors.forest100, fontSize: 12)),
              Text(_rupiah(balance.total),
                  style: const TextStyle(
                      color: MoneyUiColors.cream50,
                      fontSize: 27,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -.4)),
            ])),
          ]),
          const SizedBox(height: 18),
          Row(children: [
            _walletMini('Jajan', balance.spend, Icons.fastfood_rounded, MoneyUiColors.coral100),
            const SizedBox(width: 8),
            _walletMini('Tabungan', balance.save, Icons.savings_rounded, MoneyUiColors.honey500),
            const SizedBox(width: 8),
            _walletMini('Berbagi', balance.share, Icons.volunteer_activism_rounded, MoneyUiColors.forest100),
          ]),
        ]),
      );

  Widget _walletMini(String label, int amount, IconData icon, Color color) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              color: Colors.white.withOpacity(.11),
              borderRadius: BorderRadius.circular(15)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(height: 5),
            Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700)),
            const SizedBox(height: 3),
            Text(_rupiah(amount),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
          ]),
        ),
      );

  Widget _quickAction(IconData icon, String title, Color bg, Color color, VoidCallback action) =>
      Expanded(
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            onTap: action,
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: MoneyUiColors.cream200),
              ),
              child: Column(children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
                  child: Icon(icon, color: color, size: 21),
                ),
                const SizedBox(height: 6),
                Text(title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700)),
              ]),
            ),
          ),
        ),
      );

  Widget _pendingCard(MoneyTask task) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: MoneyUiColors.honey100,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: MoneyUiColors.honey500),
        ),
        child: Row(children: [
          const Icon(Icons.pending_actions_rounded, color: MoneyUiColors.honey700),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('MENUNGGU PERSETUJUAN',
                style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: MoneyUiColors.honey700)),
            Text(task.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w800)),
            Text('Imbalan ${_rupiah(task.reward)}', style: const TextStyle(fontSize: 11)),
          ])),
          const SizedBox(width: 6),
          FilledButton(
            onPressed: () => _approveTask(task),
            style: FilledButton.styleFrom(
              backgroundColor: MoneyUiColors.forest700,
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            child: const Text('Setujui'),
          ),
        ]),
      );

  Widget _wallets() {
    final balance = state.selectedBalance;
    final transactions = state.transactions[state.selectedChildId] ?? const <MoneyTransaction>[];
    return _pageList([
      _childSwitcher(),
      const SizedBox(height: 18),
      const Text('Dompet keluarga', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: MoneyUiColors.forest900)),
      const SizedBox(height: 5),
      Text('Saldo ${state.selectedChild.name} dibagi untuk tujuan yang berbeda.',
          style: const TextStyle(color: MoneyUiColors.muted)),
      const SizedBox(height: 14),
      _walletCard('Jajan', 'Untuk kebutuhan dan jajan harian', balance.spend,
          Icons.fastfood_rounded, MoneyUiColors.coral600, MoneyUiColors.coral50),
      _walletCard('Tabungan', 'Untuk impian dan target masa depan', balance.save,
          Icons.savings_rounded, MoneyUiColors.honey700, MoneyUiColors.honey100),
      _walletCard('Berbagi', 'Untuk kebaikan kepada sesama', balance.share,
          Icons.volunteer_activism_rounded, MoneyUiColors.forest700, MoneyUiColors.forest50),
      const SizedBox(height: 18),
      _sectionHeader('Riwayat transaksi', onTap: _addTransaction),
      if (transactions.isEmpty) _empty('Belum ada transaksi.') else ...transactions.map(_transactionTile),
    ]);
  }

  Widget _walletCard(String title, String description, int amount, IconData icon,
          Color color, Color background) =>
      Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: MoneyUiColors.cream200),
        ),
        child: Row(children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(15)),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
            Text(description, style: const TextStyle(fontSize: 11, color: MoneyUiColors.muted)),
          ])),
          const SizedBox(width: 8),
          Text(_rupiah(amount), style: TextStyle(fontWeight: FontWeight.w900, color: color)),
        ]),
      );

  Widget _missions() {
    final tasks = state.tasks[state.selectedChildId] ?? const <MoneyTask>[];
    return _pageList([
      _childSwitcher(),
      const SizedBox(height: 18),
      Row(children: [
        const Expanded(child: Text('Misi anak', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: MoneyUiColors.forest900))),
        FilledButton.icon(onPressed: _addMission, icon: const Icon(Icons.add_rounded), label: const Text('Misi Baru')),
      ]),
      const SizedBox(height: 12),
      if (tasks.isEmpty)
        _empty('Belum ada misi untuk ${state.selectedChild.name}.')
      else
        ...tasks.map((task) {
          final pending = task.status == TaskStatus.waitingApproval;
          final completed = task.status == TaskStatus.completed;
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: pending ? MoneyUiColors.honey500 : MoneyUiColors.cream200),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(task.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
                Text('+${_rupiah(task.reward)}', style: const TextStyle(color: MoneyUiColors.forest700, fontWeight: FontWeight.w900)),
              ]),
              const SizedBox(height: 9),
              Row(children: [
                _statusPill(completed ? 'Selesai' : pending ? 'Menunggu Persetujuan' : 'Aktif',
                    completed ? MoneyUiColors.forest50 : pending ? MoneyUiColors.honey100 : MoneyUiColors.coral50,
                    completed ? MoneyUiColors.forest700 : pending ? MoneyUiColors.honey700 : MoneyUiColors.coral600),
                const Spacer(),
                if (pending) FilledButton(onPressed: () => _approveTask(task), child: const Text('Setujui & Bayar')),
              ]),
            ]),
          );
        }),
      OutlinedButton.icon(onPressed: _addMission, icon: const Icon(Icons.add), label: const Text('Buat misi baru')),
    ]);
  }

  Widget _goals() {
    final goals = state.goals[state.selectedChildId] ?? const <SavingsGoal>[];
    return _pageList([
      _childSwitcher(),
      const SizedBox(height: 18),
      Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Target tabungan', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: MoneyUiColors.forest900)),
          Text('Saldo Tabungan: ${_rupiah(state.selectedBalance.save)}',
              style: const TextStyle(color: MoneyUiColors.honey700, fontSize: 12, fontWeight: FontWeight.w700)),
        ])),
        FilledButton.icon(onPressed: _addGoal, icon: const Icon(Icons.add), label: const Text('Target')),
      ]),
      const SizedBox(height: 12),
      if (goals.isEmpty) _empty('Belum ada target tabungan.') else ...goals.map((goal) {
        final done = goal.current >= goal.target;
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(19), border: Border.all(color: MoneyUiColors.cream200)),
          child: Column(children: [
            Row(children: [
              Container(width: 44, height: 44, decoration: BoxDecoration(color: done ? MoneyUiColors.forest100 : MoneyUiColors.honey100, borderRadius: BorderRadius.circular(14)), child: Icon(done ? Icons.check_rounded : Icons.flag_rounded, color: done ? MoneyUiColors.forest700 : MoneyUiColors.honey700)),
              const SizedBox(width: 11),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(goal.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                Text(done ? 'Target tercapai!' : 'Kurang ${_rupiah(goal.target - goal.current)}', style: const TextStyle(fontSize: 11, color: MoneyUiColors.muted)),
              ])),
              Text('${(goal.progress * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.w900, color: MoneyUiColors.honey700)),
            ]),
            const SizedBox(height: 12),
            ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: goal.progress, minHeight: 9, backgroundColor: MoneyUiColors.cream100, color: done ? MoneyUiColors.forest600 : MoneyUiColors.honey500)),
            const SizedBox(height: 9),
            Row(children: [
              Expanded(child: Text('${_rupiah(goal.current)} / ${_rupiah(goal.target)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700))),
              if (!done) TextButton(onPressed: () => _contribute(goal), child: const Text('+ Kontribusi')),
            ]),
          ]),
        );
      }),
    ]);
  }

  Widget _account() {
    final email = state.auth?.currentUser?.email ?? 'Mode demo';
    return _pageList([
      Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: MoneyUiColors.cream200)),
        child: Row(children: [
          CircleAvatar(backgroundColor: MoneyUiColors.forest700, child: Text(_parentName().isEmpty ? 'O' : _parentName()[0].toUpperCase(), style: const TextStyle(color: MoneyUiColors.honey500, fontWeight: FontWeight.w900))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_parentName(), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            Text(email, style: const TextStyle(fontSize: 11, color: MoneyUiColors.muted)),
          ])),
        ]),
      ),
      const SizedBox(height: 18),
      const Text('Profil anak', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
      const SizedBox(height: 8),
      ...state.children.map((child) => Card(
        color: Colors.white,
        child: ListTile(
          leading: _avatarPreview(avatar: child.avatar, photoPath: child.photoPath),
          title: Text(child.name, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text('Usia ${child.age} tahun'),
          trailing: Text(_rupiah(state.balances[child.id]?.total ?? 0), style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
      )),
      OutlinedButton.icon(onPressed: _addChild, icon: const Icon(Icons.person_add_alt_1_rounded), label: const Text('Tambah profil anak')),
      const SizedBox(height: 12),
      Card(color: Colors.white, child: ListTile(
        leading: const Icon(Icons.lock_outline_rounded, color: MoneyUiColors.forest700),
        title: const Text('PIN orang tua', style: TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(state.pinConfigured ? 'PIN sudah diatur di perangkat ini' : 'Tambahkan PIN untuk beralih dari Mode Anak'),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: _setPin,
      )),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: state.isConfigured ? () => _confirmSignOut() : null,
        icon: const Icon(Icons.logout_rounded),
        label: const Text('Keluar dari akun'),
        style: OutlinedButton.styleFrom(foregroundColor: MoneyUiColors.coral600),
      ),
      if (!state.isConfigured) const Padding(
        padding: EdgeInsets.only(top: 12),
        child: Text('Mode demo: data contoh hanya tersimpan sementara di perangkat.', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: MoneyUiColors.muted)),
      ),
    ]);
  }

  Widget _buildChildMode() {
    final child = state.selectedChild;
    final tasks = state.tasks[state.selectedChildId] ?? const <MoneyTask>[];
    return Scaffold(
      backgroundColor: MoneyUiColors.cream50,
      appBar: AppBar(
        backgroundColor: MoneyUiColors.cream50,
        title: Text('Hai, ${child.name}!', style: const TextStyle(fontWeight: FontWeight.w900, color: MoneyUiColors.forest900)),
        actions: [TextButton.icon(onPressed: _exitChildMode, icon: const Icon(Icons.lock_outline), label: const Text('Orang Tua'))],
      ),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: MoneyUiColors.forest700, borderRadius: BorderRadius.circular(24)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _avatarPreview(avatar: child.avatar, photoPath: child.photoPath, size: 76),
            const SizedBox(height: 8),
            const Text('Total uang kamu', style: TextStyle(color: MoneyUiColors.forest100)),
            Text(_rupiah(state.selectedBalance.total), style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900)),
          ]),
        ),
        const SizedBox(height: 18),
        const Text('Dompetku', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        _walletCard('Jajan', 'Untuk kebutuhan dan jajan harian', state.selectedBalance.spend, Icons.fastfood_rounded, MoneyUiColors.coral600, MoneyUiColors.coral50),
        _walletCard('Tabungan', 'Untuk impian dan target', state.selectedBalance.save, Icons.savings_rounded, MoneyUiColors.honey700, MoneyUiColors.honey100),
        _walletCard('Berbagi', 'Untuk berbagi kebaikan', state.selectedBalance.share, Icons.volunteer_activism_rounded, MoneyUiColors.forest700, MoneyUiColors.forest50),
        const SizedBox(height: 8),
        const Text('Misi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        if (tasks.where((task) => task.status != TaskStatus.completed).isEmpty)
          _empty('Belum ada misi. Tanya orang tua untuk membuat misi baru.')
        else
          ...tasks.where((task) => task.status != TaskStatus.completed).map((task) => Card(
            color: Colors.white,
            child: ListTile(
              leading: const CircleAvatar(backgroundColor: MoneyUiColors.honey100, child: Icon(Icons.star_rounded, color: MoneyUiColors.honey700)),
              title: Text(task.title, style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(task.status == TaskStatus.waitingApproval ? 'Menunggu persetujuan orang tua' : 'Imbalan ${_rupiah(task.reward)}'),
              trailing: task.status == TaskStatus.active ? FilledButton(onPressed: () => _submitTask(task), child: const Text('Selesai')) : const Icon(Icons.hourglass_top_rounded),
            ),
          )),
      ]),
    );
  }

  Widget _transactionTile(MoneyTransaction transaction) {
    final income = transaction.type == TransactionType.income;
    final icon = switch (transaction.wallet) {
      WalletType.spend => Icons.fastfood_rounded,
      WalletType.save => Icons.savings_rounded,
      WalletType.share => Icons.volunteer_activism_rounded,
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: MoneyUiColors.cream200)),
      child: Row(children: [
        CircleAvatar(backgroundColor: income ? MoneyUiColors.forest50 : MoneyUiColors.coral50, child: Icon(icon, size: 19, color: income ? MoneyUiColors.forest700 : MoneyUiColors.coral600)),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(transaction.description, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
          Text('${transaction.wallet.name} • ${income ? 'Pemasukan' : 'Pengeluaran'}', style: const TextStyle(fontSize: 10, color: MoneyUiColors.muted)),
        ])),
        const SizedBox(width: 8),
        Text('${income ? '+' : '−'}${_rupiah(transaction.amount)}', style: TextStyle(fontWeight: FontWeight.w900, color: income ? MoneyUiColors.forest700 : MoneyUiColors.coral600)),
      ]),
    );
  }

  Widget _sectionHeader(String title, {VoidCallback? onTap}) => Row(children: [
        Expanded(child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: MoneyUiColors.forest900))),
        if (onTap != null) TextButton(onPressed: onTap, child: const Text('Lihat semua')),
      ]);

  Widget _statusPill(String label, Color bg, Color fg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
        child: Text(label, style: TextStyle(color: fg, fontSize: 10, fontWeight: FontWeight.w800)),
      );

  Widget _empty(String message) => Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: MoneyUiColors.cream200)),
        child: Column(children: [
          const Icon(Icons.inbox_rounded, color: MoneyUiColors.forest600, size: 30),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center, style: const TextStyle(color: MoneyUiColors.muted)),
        ]),
      );

  Widget _errorCard(String message, VoidCallback retry) => Card(
        color: MoneyUiColors.coral50,
        child: ListTile(
          leading: const Icon(Icons.cloud_off_rounded, color: MoneyUiColors.coral600),
          title: const Text('Data belum termuat'),
          subtitle: Text(message, maxLines: 2, overflow: TextOverflow.ellipsis),
          trailing: IconButton(onPressed: retry, icon: const Icon(Icons.refresh_rounded)),
        ),
      );

  Future<void> _addTransaction() async {
    final description = TextEditingController();
    final amount = TextEditingController();
    var type = TransactionType.income;
    var wallet = WalletType.spend;
    final saved = await _showFormSheet(
      title: 'Catat uang • ${state.selectedChild.name}',
      fields: [
        TextField(controller: description, textCapitalization: TextCapitalization.sentences, decoration: const InputDecoration(labelText: 'Keterangan', prefixIcon: Icon(Icons.notes_rounded))),
        const SizedBox(height: 12),
        TextField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Nominal Rupiah', prefixIcon: Icon(Icons.payments_outlined))),
        const SizedBox(height: 12),
        StatefulBuilder(builder: (context, setLocal) => DropdownButtonFormField<TransactionType>(
          value: type,
          decoration: const InputDecoration(labelText: 'Jenis transaksi'),
          items: const [DropdownMenuItem(value: TransactionType.income, child: Text('Pemasukan')), DropdownMenuItem(value: TransactionType.expense, child: Text('Pengeluaran'))],
          onChanged: (value) => setLocal(() => type = value ?? type),
        )),
        const SizedBox(height: 12),
        StatefulBuilder(builder: (context, setLocal) => DropdownButtonFormField<WalletType>(
          value: wallet,
          decoration: const InputDecoration(labelText: 'Dompet'),
          items: const [DropdownMenuItem(value: WalletType.spend, child: Text('Jajan')), DropdownMenuItem(value: WalletType.save, child: Text('Tabungan')), DropdownMenuItem(value: WalletType.share, child: Text('Berbagi'))],
          onChanged: (value) => setLocal(() => wallet = value ?? wallet),
        )),
      ],
    );
    if (saved == true) {
      try {
        await state.addTransaction(description: description.text, amount: _parseAmount(amount.text), wallet: wallet, type: type);
        _snack('Transaksi berhasil disimpan.');
      } catch (error) {
        _snack(_cleanError(error), error: true);
      }
    }
    description.dispose();
    amount.dispose();
  }

  Future<void> _addMission() async {
    final title = TextEditingController();
    final reward = TextEditingController();
    final saved = await _showFormSheet(title: 'Buat misi baru', fields: [
      TextField(controller: title, textCapitalization: TextCapitalization.sentences, decoration: const InputDecoration(labelText: 'Nama misi', prefixIcon: Icon(Icons.stars_rounded))),
      const SizedBox(height: 12),
      TextField(controller: reward, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Imbalan (Rp)', prefixIcon: Icon(Icons.payments_outlined))),
    ]);
    if (saved == true) {
      try {
        await state.addTask(title.text, _parseAmount(reward.text));
        _snack('Misi berhasil dibuat.');
      } catch (error) {
        _snack(_cleanError(error), error: true);
      }
    }
    title.dispose();
    reward.dispose();
  }

  Future<void> _addGoal() async {
    final title = TextEditingController();
    final target = TextEditingController();
    final saved = await _showFormSheet(title: 'Buat target tabungan', fields: [
      TextField(controller: title, textCapitalization: TextCapitalization.sentences, decoration: const InputDecoration(labelText: 'Nama impian', prefixIcon: Icon(Icons.flag_rounded))),
      const SizedBox(height: 12),
      TextField(controller: target, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Target (Rp)', prefixIcon: Icon(Icons.savings_outlined))),
    ]);
    if (saved == true) {
      try {
        await state.addGoal(title.text, _parseAmount(target.text));
        _snack('Target tabungan berhasil dibuat.');
      } catch (error) {
        _snack(_cleanError(error), error: true);
      }
    }
    title.dispose();
    target.dispose();
  }

  Future<void> _contribute(SavingsGoal goal) async {
    final amount = TextEditingController();
    final saved = await _showFormSheet(title: 'Menabung ke ${goal.title}', fields: [
      TextField(controller: amount, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Nominal (saldo Tabungan ${_rupiah(state.selectedBalance.save)})', prefixIcon: const Icon(Icons.savings_rounded))),
    ]);
    if (saved == true) {
      try {
        await state.contributeToGoal(goal, _parseAmount(amount.text));
        _snack('Kontribusi berhasil dicatat.');
      } catch (error) {
        _snack(_cleanError(error), error: true);
      }
    }
    amount.dispose();
  }

  Future<void> _addChild() async {
    final name = TextEditingController();
    var avatar = 'girl_happy';
    String? photoPath;
    var age = '5-7';
    final saved = await _showFormSheet(title: 'Tambah profil anak', fields: [
      TextField(controller: name, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Nama anak', prefixIcon: Icon(Icons.person_outline_rounded))),
      const SizedBox(height: 12),
      StatefulBuilder(builder: (context, setLocal) => DropdownButtonFormField<String>(
        value: age,
        decoration: const InputDecoration(labelText: 'Kelompok usia'),
        items: const [DropdownMenuItem(value: '5-7', child: Text('5–7 tahun')), DropdownMenuItem(value: '8-10', child: Text('8–10 tahun')), DropdownMenuItem(value: '11-13', child: Text('11–13 tahun')), DropdownMenuItem(value: '14+', child: Text('14+ tahun'))],
        onChanged: (value) => setLocal(() => age = value ?? age),
      )),
      const SizedBox(height: 12),
      StatefulBuilder(builder: (context, setLocal) => _avatarPicker(
        avatar: avatar,
        photoPath: photoPath,
        onEmoji: (value) => setLocal(() => avatar = value),
        onPhoto: (value) => setLocal(() => photoPath = value),
      )),
    ]);
    if (saved == true) {
      try {
        await state.addChild(name.text, age, avatar, photoPath: photoPath);
        _snack('Profil anak berhasil dibuat.');
      } catch (error) {
        _snack(_cleanError(error), error: true);
      }
    }
    name.dispose();
  }

  Widget _avatarPicker({required String avatar, required String? photoPath, required ValueChanged<String> onEmoji, required ValueChanged<String?> onPhoto}) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Avatar anak', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: MoneyUiColors.forest900.withOpacity(.72))),
          const SizedBox(height: 8),
          Row(children: [
            _avatarPreview(avatar: avatar, photoPath: photoPath, size: 58),
            const SizedBox(width: 12),
            Expanded(child: OutlinedButton.icon(
              onPressed: () async {
                final image = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 82, maxWidth: 720);
                if (image != null) onPhoto(image.path);
              },
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Pilih Foto Sendiri'),
            )),
          ]),
          const SizedBox(height: 12),
          const Text('Atau Pilih Ikon Karakter Anak', style: TextStyle(fontSize: 11, color: MoneyUiColors.muted, fontWeight: FontWeight.w700)),
          const SizedBox(height: 7),
          GridView.count(
            crossAxisCount: 6,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: _avatarOptions.map((item) => InkWell(
              onTap: () { onEmoji(item); onPhoto(null); },
              borderRadius: BorderRadius.circular(99),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _avatarBackground(item),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: item == avatar && photoPath == null ? MoneyUiColors.forest700 : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Icon(_avatarIcon(item), color: _avatarColor(item), size: 27),
              ),
            )).toList(),
          ),
        ],
      );

  IconData _avatarIcon(String id) => switch (id) {
        'girl_happy' => Icons.face_3_rounded,
        'boy_happy' => Icons.face_rounded,
        'girl_cute' => Icons.face_4_rounded,
        'boy_cool' => Icons.face_6_rounded,
        'kid_person' => Icons.person_rounded,
        'kid_girl_person' => Icons.person_3_rounded,
        _ => Icons.face_rounded,
      };

  Color _avatarBackground(String id) => switch (id) {
        'girl_happy' => const Color(0xFFFFE0E6),
        'boy_happy' => const Color(0xFFE6F2FB),
        'girl_cute' => MoneyUiColors.honey100,
        'boy_cool' => MoneyUiColors.forest100,
        'kid_person' => const Color(0xFFFFE8D6),
        'kid_girl_person' => const Color(0xFFEDE7F6),
        _ => MoneyUiColors.forest50,
      };

  Color _avatarColor(String id) => switch (id) {
        'girl_happy' => const Color(0xFFC04568),
        'boy_happy' => const Color(0xFF2B7BB9),
        'girl_cute' => MoneyUiColors.honey700,
        'boy_cool' => MoneyUiColors.forest700,
        'kid_person' => MoneyUiColors.coral600,
        'kid_girl_person' => const Color(0xFF5E35B1),
        _ => MoneyUiColors.forest700,
      };

  Widget _avatarPreview({required String avatar, required String? photoPath, double size = 44}) => CircleAvatar(
        radius: size / 2,
        backgroundColor: _avatarBackground(avatar),
        backgroundImage: photoPath == null ? null : Image.file(File(photoPath)).image,
        child: photoPath == null ? Icon(_avatarIcon(avatar), color: _avatarColor(avatar), size: size * .55) : null,
      );

  Future<bool?> _showFormSheet({required String title, required List<Widget> fields}) =>
      showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        backgroundColor: MoneyUiColors.cream50,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
        builder: (context) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
            child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Center(child: Container(width: 42, height: 4, decoration: BoxDecoration(color: MoneyUiColors.cream200, borderRadius: BorderRadius.circular(20)))),
              const SizedBox(height: 18),
              Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: MoneyUiColors.forest900)),
              const SizedBox(height: 18),
              ...fields,
              const SizedBox(height: 20),
              SizedBox(height: 50, child: FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Simpan'))),
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
            ])),
          ),
        ),
      );

  Future<void> _approveTask(MoneyTask task) async {
    try {
      await state.approveTask(task);
      _snack('Misi disetujui dan imbalan dicatat.');
    } catch (error) {
      _snack(_cleanError(error), error: true);
    }
  }

  Future<void> _submitTask(MoneyTask task) async {
    try {
      await state.submitTask(task);
      _snack('Misi dikirim untuk persetujuan orang tua.');
    } catch (error) {
      _snack(_cleanError(error), error: true);
    }
  }

  Future<void> _setPin() async {
    final pin = await _pinDialog('Atur PIN orang tua');
    if (pin == null) return;
    try {
      await state.setParentPin(pin);
      _snack('PIN disimpan di perangkat ini.');
    } catch (error) {
      _snack(_cleanError(error), error: true);
    }
  }

  Future<void> _exitChildMode() async {
    if (!state.pinConfigured) {
      state.enterParentMode();
      return;
    }
    final pin = await _pinDialog('Masukkan PIN orang tua');
    if (pin == null) return;
    if (await state.verifyParentPin(pin)) {
      state.enterParentMode();
    } else {
      _snack('PIN tidak sesuai.', error: true);
    }
  }

  Future<String?> _pinDialog(String title) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(controller: controller, autofocus: true, obscureText: true, keyboardType: TextInputType.number, maxLength: 6, decoration: const InputDecoration(labelText: 'PIN 4–6 angka')),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')), FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Simpan'))],
      ),
    );
    controller.dispose();
    return result;
  }

  Future<void> _confirmSignOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text('Kamu perlu masuk lagi untuk melihat data keluarga.'),
        actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Keluar'))],
      ),
    );
    if (confirmed == true) await state.signOut();
  }

  void _snack(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message, style: const TextStyle(fontWeight: FontWeight.w600)),
      backgroundColor: error ? MoneyUiColors.coral600 : MoneyUiColors.forest900,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      margin: const EdgeInsets.all(16),
    ));
  }

  int _parseAmount(String value) => int.tryParse(value.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
  String _cleanError(Object error) => error.toString().replaceFirst('Bad state: ', '').replaceFirst('Invalid argument(s): ', '');
}
