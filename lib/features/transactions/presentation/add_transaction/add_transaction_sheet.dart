// =============================================================================
// add_transaction_sheet.dart - YANGI OPERATSIYA FORMASI (iOS sheet)
// =============================================================================
// iOS'dagi "sheet": pastdan chiqadi, orqadagi ekran biroz kichrayadi,
// pastga surib yopiladi. Natijani qaytaradi: saqlangan operatsiya ID'si
// yoki `null` (bekor qilindi).
//
//   final id = await showAddTransactionSheet(
//     context,
//     type: TransactionType.expense,
//   );
//
// React'da `const result = await openModal(<AddForm />)` ko'rinishidagi
// "promise qaytaradigan modal" pattern'iga o'xshaydi.
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hamyon/core/design_system/design_system.dart';
import 'package:hamyon/core/formatting/amount_input.dart';
import 'package:hamyon/core/formatting/date_format.dart';
import 'package:hamyon/core/providers/core_providers.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_type.dart';
import 'package:hamyon/features/transactions/presentation/add_transaction/category_picker.dart';
import 'package:hamyon/features/transactions/presentation/add_transaction/transaction_draft.dart';
import 'package:hamyon/features/transactions/presentation/add_transaction/transaction_form_controller.dart';
import 'package:hamyon/features/transactions/presentation/providers/transactions_controller.dart';

/// Sheet'ni ochadi. Saqlansa - yangi operatsiya ID'si, aks holda `null`.
Future<String?> showAddTransactionSheet(
  BuildContext context, {
  required TransactionType type,
}) => showCupertinoSheet<String>(
  context: context,
  // `scrollController` - sheet ichidagi ro'yxat scroll'i va "pastga surib
  // yopish" imo-ishorasi bir-biriga xalaqit bermasligi uchun.
  scrollableBuilder: (context, scrollController) => AddTransactionSheet(
    initialType: type,
    scrollController: scrollController,
  ),
);

// `ConsumerStatefulWidget` - o'z ichki holati bor + Riverpod'ni o'qiy oladi.
// Ichki holat bu yerda `TextEditingController`lar: ular yaratiladi va
// albatta `dispose` qilinishi kerak. React'dagi `useRef` + `useEffect`
// cleanup'iga o'xshaydi.
class AddTransactionSheet extends ConsumerStatefulWidget {
  const new({
    required this.initialType,
    required this.scrollController,
    super.key,
  });

  final TransactionType initialType;
  final ScrollController scrollController;

  @override
  ConsumerState<AddTransactionSheet> createState() =>
      _AddTransactionSheetState();
}

class _AddTransactionSheetState extends ConsumerState<AddTransactionSheet> {
  // `TextEditingController` - maydon matnini boshqaradi.
  // React'dagi controlled input'ning `value` + `ref`i birga.
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  // `widget.initialType` - StatefulWidget'da prop'larga `widget.` orqali
  // murojaat qilinadi (React class component'dagi `this.props`).
  TransactionFormProvider get _form =>
      transactionFormProvider(initialType: widget.initialType);

  @override
  void dispose() {
    // Xotira oqib ketmasin (memory leak). React'dagi cleanup funksiyasi.
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    try {
      final id = await ref.read(_form.notifier).submit();
      // `await`dan keyin widget hali ekrandami? (`mounted` - State'ning
      // o'z xususiyati; context.mounted bilan bir xil ma'no).
      if (!mounted) return;
      Navigator.of(context).pop(id);
    } on Object catch (error) {
      if (!mounted) return;
      await showCupertinoDialog<void>(
        context: context,
        builder: (context) => CupertinoAlertDialog(
          title: const Text("Saqlab bo'lmadi"),
          content: Text('$error'),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _pickDate(DateTime current) {
    final now = ref.read(clockProvider)();
    // `showCupertinoModalPopup` - pastdan chiqadigan kichik panel
    // (iOS'dagi g'ildirakli sana tanlagich uchun standart joy).
    return showCupertinoModalPopup<void>(
      context: context,
      builder: (context) => Container(
        height: 260,
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: SafeArea(
          top: false,
          child: CupertinoDatePicker(
            mode: CupertinoDatePickerMode.date,
            initialDateTime: current,
            // Kelajakdagi sanani tanlab bo'lmaydi.
            maximumDate: now,
            onDateTimeChanged: ref.read(_form.notifier).setDate,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(_form);
    final isSaving = ref.watch(transactionsControllerProvider).isLoading;
    final today = ref.watch(clockProvider)();
    final amountError = draft.amountError;

    return CupertinoPageScaffold(
      backgroundColor: AppColors.background.resolveFrom(context),
      navigationBar: CupertinoNavigationBar(
        automaticallyImplyLeading: false,
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text('Bekor qilish'),
        ),
        middle: Text(switch (draft.type) {
          TransactionType.expense => 'Yangi xarajat',
          TransactionType.income => 'Yangi daromad',
        }),
        trailing: isSaving
            ? const CupertinoActivityIndicator()
            : CupertinoButton(
                padding: EdgeInsets.zero,
                // Forma to'liq bo'lmaguncha tugma o'chiq (iOS odati).
                onPressed: draft.canSubmit ? _submit : null,
                child: const Text(
                  'Saqlash',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
      ),
      child: ListView(
        controller: widget.scrollController,
        // ⚠️ `padding` ATAYLAB berilmagan. Xira nav bar ostidan kontent
        // o'tishi uchun CupertinoPageScaffold yuqori joyni (nav bar
        // balandligi) `MediaQuery.padding` orqali bildiradi va ListView uni
        // faqat `padding: null` bo'lsa o'zi qo'shadi. `padding` yozilsa,
        // birinchi element nav bar ORTIDA yashirinib qoladi. Bu yerdagi
        // `context` scaffold'dan yuqorida, unda padding hali 0, shuning
        // uchun `MediaQuery.paddingOf(context)` ham yordam bermaydi.
        // (8-darsda widget testi aynan shu xatoni ushladi.)
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontal,
              AppSpacing.lg,
              AppSpacing.screenHorizontal,
              0,
            ),
            // iOS segmented control. `<TransactionType>` - generic: qiymatlar
            // enum, String emas (xato yozib bo'lmaydi).
            child: CupertinoSlidingSegmentedControl<TransactionType>(
              groupValue: draft.type,
              children: const {
                TransactionType.expense: Text('Xarajat'),
                TransactionType.income: Text('Daromad'),
              },
              onValueChanged: (type) {
                if (type != null) ref.read(_form.notifier).setType(type);
              },
            ),
          ),
          _AmountField(
            controller: _amountController,
            error: amountError,
            onChanged: (text) =>
                ref.read(_form.notifier).setAmount(parseAmount(text)),
          ),
          AppSection(
            header: 'Kategoriya',
            children: [
              CategoryPicker(
                type: draft.type,
                selectedId: draft.categoryId,
                onSelected: ref.read(_form.notifier).setCategory,
              ),
            ],
          ),
          AppSection(
            children: [
              CupertinoListTile(
                leading: const Icon(CupertinoIcons.calendar),
                title: const Text('Sana'),
                additionalInfo: Text(
                  formatDayLabel(draft.occurredAt, today: today),
                ),
                trailing: const CupertinoListTileChevron(),
                onTap: () => _pickDate(draft.occurredAt),
              ),
              CupertinoListTile(
                leading: const Icon(CupertinoIcons.text_bubble),
                title: CupertinoTextField(
                  controller: _noteController,
                  placeholder: 'Izoh (ixtiyoriy)',
                  maxLength: maxNoteLength,
                  // Ro'yxat qatori ichida ramkasiz maydon (iOS Settings kabi).
                  decoration: null,
                  padding: EdgeInsets.zero,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: ref.read(_form.notifier).setNote,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }
}

class _AmountField extends StatelessWidget {
  const new({
    required this.controller,
    required this.error,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String? error;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final error = this.error;
    final secondary = AppColors.textSecondary.resolveFrom(context);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenHorizontal,
        vertical: AppSpacing.xl,
      ),
      child: Column(
        spacing: AppSpacing.xs,
        children: [
          CupertinoTextField(
            controller: controller,
            // Sheet ochilishi bilan klaviatura chiqadi: asosiy harakat - summa.
            autofocus: true,
            keyboardType: TextInputType.number,
            // Har bir o'zgarishda formatter ishlaydi: faqat raqam + guruhlash.
            inputFormatters: [AmountInputFormatter()],
            textAlign: TextAlign.center,
            style: AppTypography.amount,
            placeholder: '0',
            placeholderStyle: AppTypography.amount.copyWith(color: secondary),
            suffix: Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: Text(
                "so'm",
                style: AppTypography.title2.copyWith(color: secondary),
              ),
            ),
            decoration: null,
            onChanged: onChanged,
          ),
          if (error != null)
            Text(
              error,
              style: AppTypography.footnote.copyWith(
                color: AppColors.expense.resolveFrom(context),
              ),
            ),
        ],
      ),
    );
  }
}
