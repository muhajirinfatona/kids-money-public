import 'package:flutter/material.dart';
import '../../../application/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/currency_input.dart';
import '../../../domain/models/kids_money_models.dart';

/// Child Mode Tab 3: "Boleh Beli?" interactive calculator + offline Teman AI chat.
class ChildAiHelperTab extends StatefulWidget {
  const ChildAiHelperTab({super.key, required this.state});

  final AppState state;

  @override
  State<ChildAiHelperTab> createState() => _ChildAiHelperTabState();
}

class _ChildAiHelperTabState extends State<ChildAiHelperTab> {
  final _itemController = TextEditingController();
  final _priceController = TextEditingController();
  final _chatController = TextEditingController();

  WalletType _calcWallet = WalletType.spend;
  PurchaseEvaluation? _calcResult;

  final List<_ChatMessage> _messages = [
    const _ChatMessage(
      isUser: false,
      text:
          'Halo! Aku Teman AI. Tanyakan apa saja tentang menabung, jajan, atau cek "Boleh beli barang ini nggak?" di sini!',
    ),
  ];

  static const _starterPrompts = [
    'Boleh beli mainan Rp30.000?',
    'Kenapa harus menabung?',
    'Bedanya butuh dan ingin?',
  ];

  @override
  void dispose() {
    _itemController.dispose();
    _priceController.dispose();
    _chatController.dispose();
    super.dispose();
  }

  void _runCalculator() {
    final price = CurrencyInput.parseAmount(_priceController.text);
    final itemName = _itemController.text.trim().isEmpty
        ? 'barang ini'
        : _itemController.text.trim();
    if (price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan harga barangnya dulu ya!')),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _calcResult = widget.state.evaluatePurchase(
        price: price,
        itemName: itemName,
        wallet: _calcWallet,
      );
    });
  }

  void _sendChat(String rawText) {
    final text = rawText.trim();
    if (text.isEmpty) return;
    _chatController.clear();
    FocusScope.of(context).unfocus();

    final reply = _generateOfflineReply(text);
    setState(() {
      _messages.add(_ChatMessage(isUser: true, text: text));
      _messages.add(_ChatMessage(isUser: false, text: reply));
    });
  }

  String _generateOfflineReply(String query) {
    final lower = query.toLowerCase();
    final balance = widget.state.selectedBalance;
    final goal = widget.state.selectedGoal;

    // Extract any Rupiah-like number in the question for smart purchase evaluation.
    final numberMatch = RegExp(r'(\d[\d\.]*)').firstMatch(lower);
    if (numberMatch != null &&
        (lower.contains('beli') ||
            lower.contains('harga') ||
            lower.contains('boleh') ||
            lower.contains('rp'))) {
      final rawNum = numberMatch.group(1)!.replaceAll('.', '');
      final price = int.tryParse(rawNum) ?? 0;
      if (price > 0) {
        final eval = widget.state.evaluatePurchase(
          price: price,
          itemName: 'barang itu',
          wallet: WalletType.spend,
        );
        final statusLine = eval.canAfford
            ? 'Sisa saldo Jajan kamu nanti: ${AppFormat.rupiah(eval.remainingAfter)}.'
            : 'Saldo Jajan kamu sekarang ${AppFormat.rupiah(balance.spend)}, jadi masih kurang ${AppFormat.rupiah(eval.remainingAfter.abs())}.';
        return '${eval.message} $statusLine';
      }
    }

    if (lower.contains('menabung') || lower.contains('tabung')) {
      final goalHint = goal != null
          ? ' Kamu juga lagi mengejar target "${goal.title}" (tinggal ${AppFormat.rupiah(goal.remaining)} lagi!).'
          : '';
      return 'Menabung itu seperti menyimpan kekuatan super untuk masa depan! Dengan menyisihkan sebagian uang ke dompet Tabungan, kamu bisa membeli barang impian tanpa bingung kehabisan uang.$goalHint';
    }

    if (lower.contains('butuh') || lower.contains('ingin')) {
      return '"Butuh" adalah barang yang penting untuk kegiatanmu, seperti buku sekolah, alat tulis, atau makanan sehat. Kalau "Ingin" adalah barang yang seru dimiliki tapi tidak mendesak, seperti mainan baru atau stiker. Yuk dahulukan yang butuh dulu!';
    }

    if (lower.contains('berbagi') || lower.contains('sedekah')) {
      return 'Berbagi membuat hati kita senang dan membantu orang lain yang membutuhkan. Saldo dompet Berbagi kamu sekarang ${AppFormat.rupiah(balance.share)} — hebat banget!';
    }

    if (lower.contains('saldo') || lower.contains('uangku')) {
      return 'Total uangmu sekarang ${AppFormat.rupiah(balance.total)}: Jajan ${AppFormat.rupiah(balance.spend)}, Tabungan ${AppFormat.rupiah(balance.save)}, dan Berbagi ${AppFormat.rupiah(balance.share)}.';
    }

    return 'Pertanyaan bagus! Tips bijak: sebelum membeli sesuatu, cek saldo Jajanmu (${AppFormat.rupiah(balance.spend)}), tanya diri sendiri apakah itu "butuh" atau "ingin", dan jangan lupa sisihkan untuk Tabungan ya!';
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        _CalculatorCard(
          itemController: _itemController,
          priceController: _priceController,
          selectedWallet: _calcWallet,
          balance: widget.state.selectedBalance,
          result: _calcResult,
          onWalletChanged: (w) => setState(() => _calcWallet = w),
          onEvaluate: _runCalculator,
        ),
        const SizedBox(height: 20),
        const Text('Tanya Teman AI', style: AppTextStyles.headingMedium),
        const SizedBox(height: 4),
        const Text(
          'Belajar mengatur uang dengan cara yang seru',
          style: AppTextStyles.caption,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _starterPrompts.map((prompt) {
            return ActionChip(
              label: Text(prompt),
              backgroundColor: AppColors.brandPrimarySoft,
              side: BorderSide(
                color: AppColors.brandPrimary.withValues(alpha: 0.3),
              ),
              onPressed: () => _sendChat(prompt),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        ..._messages.map((msg) => _ChatBubble(message: msg)),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _chatController,
                textInputAction: TextInputAction.send,
                onSubmitted: _sendChat,
                decoration: const InputDecoration(
                  hintText: 'Tulis pertanyaanmu di sini...',
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 48,
              height: 48,
              child: FilledButton(
                onPressed: () => _sendChat(_chatController.text),
                style: FilledButton.styleFrom(
                  padding: EdgeInsets.zero,
                ),
                child: const Icon(Icons.send_rounded),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CalculatorCard extends StatelessWidget {
  const _CalculatorCard({
    required this.itemController,
    required this.priceController,
    required this.selectedWallet,
    required this.balance,
    required this.result,
    required this.onWalletChanged,
    required this.onEvaluate,
  });

  final TextEditingController itemController;
  final TextEditingController priceController;
  final WalletType selectedWallet;
  final WalletBalance balance;
  final PurchaseEvaluation? result;
  final ValueChanged<WalletType> onWalletChanged;
  final VoidCallback onEvaluate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.childCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFCD34D), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.brandAccentSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.psychology_alt_rounded,
                  color: AppColors.brandAccent,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kalkulator "Boleh Beli?"',
                      style: AppTextStyles.headingMedium,
                    ),
                    Text(
                      'Cek dulu sebelum jajan!',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: itemController,
            decoration: const InputDecoration(
              labelText: 'Nama barang',
              hintText: 'Contoh: Mainan / Komik',
            ),
          ),
          const SizedBox(height: 12),
          CurrencyInput(
            controller: priceController,
            label: 'Harganya berapa?',
            presets: const [10000, 20000, 30000, 50000],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: WalletType.values.map((w) {
              return ChoiceChip(
                label: Text(
                  '${w.label} (${AppFormat.compactRupiah(balance.amountFor(w))})',
                ),
                selected: selectedWallet == w,
                onSelected: (_) => onWalletChanged(w),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onEvaluate,
              icon: const Icon(Icons.calculate_rounded),
              label: const Text('Cek Sekarang'),
            ),
          ),
          if (result != null) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: !result!.canAfford
                    ? AppColors.dangerBg
                    : result!.needsThinking
                        ? AppColors.warningBg
                        : AppColors.successBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    result!.message,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.childTextPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    result!.canAfford
                        ? 'Sisa saldo nanti: ${AppFormat.rupiah(result!.remainingAfter)}'
                        : 'Kurang: ${AppFormat.rupiah(result!.remainingAfter.abs())}',
                    style: AppTextStyles.amountSmall.copyWith(
                      color: !result!.canAfford
                          ? AppColors.danger
                          : result!.needsThinking
                              ? AppColors.warning
                              : AppColors.success,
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
}

class _ChatMessage {
  const _ChatMessage({required this.isUser, required this.text});

  final bool isUser;
  final String text;
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message});

  final _ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 300),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isUser ? AppColors.brandPrimary : AppColors.childCard,
          borderRadius: BorderRadius.circular(16),
          border: isUser ? null : Border.all(color: AppColors.parentBorder),
        ),
        child: Text(
          message.text,
          style: AppTextStyles.body.copyWith(
            color: isUser ? Colors.white : AppColors.childTextPrimary,
          ),
        ),
      ),
    );
  }
}
