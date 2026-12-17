import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/snackbars.dart';
import '../../../core/utils/unique_id.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/expense.dart';
import '../../../data/models/expense_category.dart';
import '../../../data/models/member.dart';
import '../../../data/models/split_method.dart';
import '../../../domain/group_summary.dart';
import '../../../domain/split_calculator.dart';
import '../../groups/bloc/groups_bloc.dart';
import '../bloc/expense_form_bloc.dart';

class ExpenseFormScreen extends StatefulWidget {
  const ExpenseFormScreen({super.key, this.groupId, this.expenseId})
    : assert(groupId != null || expenseId != null);

  final String? groupId;
  final String? expenseId;

  @override
  State<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends State<ExpenseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final GroupSummary? _summary;
  late final Expense? _expense;
  late final String _userId;
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _commentController;
  final _amountControllers = <String, TextEditingController>{};
  final _weightControllers = <String, TextEditingController>{};
  late DateTime _date;
  late ExpenseCategory _category;
  late String _payerId;
  late SplitMethod _method;
  late Set<String> _selected;
  late final ExpenseFormBloc _formBloc = ExpenseFormBloc(
    groupsRepository: context.read(),
  );

  List<Member> get _members => _summary?.group.members ?? const [];

  @override
  void initState() {
    super.initState();
    final state = context.read<GroupsBloc>().state;
    final expenseId = widget.expenseId;
    final found = expenseId == null ? null : state.findExpense(expenseId);
    _summary = found?.summary ?? state.summaryById(widget.groupId ?? '');
    _expense = found?.expense;
    _userId = state.currentUserId;

    final expense = _expense;
    final memberIds = {for (final member in _members) member.id};
    _titleController = TextEditingController(text: expense?.title);
    _amountController = TextEditingController(
      text: expense == null ? '' : formatMoneyInput(expense.amount),
    );
    _commentController = TextEditingController(text: expense?.comment);
    _date = expense?.date ?? DateUtils.dateOnly(DateTime.now());
    _category = expense?.category ?? ExpenseCategory.groceries;
    _method = expense?.splitMethod ?? SplitMethod.equal;
    _payerId = [
      expense?.payerId,
      _userId,
    ].whereType<String>().firstWhere(memberIds.contains, orElse: () => '');
    if (_payerId.isEmpty && _members.isNotEmpty) _payerId = _members.first.id;
    _selected = expense == null
        ? memberIds
        : expense.split.keys.where(memberIds.contains).toSet();

    for (final member in _members) {
      final value = expense?.split[member.id];
      _amountControllers[member.id] = TextEditingController(
        text: _method == SplitMethod.amounts && value != null
            ? formatMoneyInput(value)
            : '',
      );
      _weightControllers[member.id] = TextEditingController(
        text: _method == SplitMethod.shares && value != null ? '$value' : '1',
      );
    }
  }

  @override
  void dispose() {
    _formBloc.close();
    _titleController.dispose();
    _amountController.dispose();
    _commentController.dispose();
    for (final controller in [
      ..._amountControllers.values,
      ..._weightControllers.values,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  int get _amount => parseMoney(_amountController.text) ?? 0;

  List<String> get _selectedIds => [
    for (final member in _members)
      if (_selected.contains(member.id)) member.id,
  ];

  Map<String, int> get _split => {
    for (final id in _selectedIds)
      id: switch (_method) {
        SplitMethod.equal => 1,
        SplitMethod.amounts => parseMoney(_amountControllers[id]!.text) ?? 0,
        SplitMethod.shares => int.tryParse(_weightControllers[id]!.text) ?? 0,
      },
  };

  Map<String, int> get _shares => SplitCalculator.calculate(
    amount: _amount,
    method: _method,
    values: _split,
  );

  String? get _splitError {
    if (_selected.isEmpty) return 'Виберіть хоча б одного учасника';
    final values = _split.values;
    return switch (_method) {
      SplitMethod.amounts
          when values.fold(0, (sum, value) => sum + value) != _amount =>
        'Сума часток має дорівнювати сумі витрати',
      SplitMethod.shares when values.every((value) => value <= 0) =>
        'Вкажіть частки учасників',
      _ => null,
    };
  }

  void _changeMethod(SplitMethod method) {
    if (method == SplitMethod.amounts) {
      final shares = _shares;
      for (final id in _selectedIds) {
        final controller = _amountControllers[id]!;
        if (controller.text.isEmpty) {
          controller.text = formatMoneyInput(shares[id] ?? 0);
        }
      }
    }
    setState(() => _method = method);
  }

  void _toggleMember(String memberId, bool isSelected) {
    setState(() {
      if (isSelected) {
        _selected.add(memberId);
      } else {
        _selected.remove(memberId);
      }
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateUtils.addDaysToDate(DateTime.now(), 365),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final splitError = _splitError;
    if (splitError != null) {
      showAppSnackBar(context, splitError, isError: true);
      return;
    }
    final expense = Expense(
      id: _expense?.id ?? createUniqueId(),
      groupId: _summary!.group.id,
      title: _titleController.text.trim(),
      amount: _amount,
      date: _date,
      category: _category,
      payerId: _payerId,
      split: _split,
      splitMethod: _method,
      comment: _commentController.text.trim(),
      updatedBy: _userId,
    );
    _formBloc.add(
      _expense == null
          ? ExpenseCreateRequested(expense)
          : ExpenseUpdateRequested(expense),
    );
  }

  void _onFormStateChanged(BuildContext context, ExpenseFormState state) {
    switch (state) {
      case ExpenseFormSuccess(:final action):
        showAppSnackBar(
          context,
          action == ExpenseFormAction.create
              ? 'Витрату додано'
              : 'Зміни збережено',
        );
        Navigator.of(context).pop();
      case ExpenseFormFailure(:final message):
        showAppSnackBar(context, message, isError: true);
      case ExpenseFormInitial() || ExpenseFormSubmitting():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = _expense != null;
    final appBar = AppBar(
      leading: IconButton(
        tooltip: 'Закрити',
        icon: const Icon(Icons.close),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Text(isEditing ? 'Редагування витрати' : 'Нова витрата'),
    );
    if (_summary == null) {
      return Scaffold(
        appBar: appBar,
        body: const Center(child: Text('Групу не знайдено')),
      );
    }

    return BlocProvider.value(
      value: _formBloc,
      child: BlocConsumer<ExpenseFormBloc, ExpenseFormState>(
        listener: _onFormStateChanged,
        builder: (context, formState) =>
            _buildForm(context, appBar, formState.isSubmitting),
      ),
    );
  }

  Widget _buildForm(BuildContext context, AppBar appBar, bool isSaving) {
    final isEditing = _expense != null;
    final theme = Theme.of(context);
    final shares = _shares;

    return Scaffold(
      appBar: appBar,
      body: Form(
        key: _formKey,
        child: FormPageBody(
          children: [
            TextFormField(
              controller: _titleController,
              maxLength: 60,
              textInputAction: TextInputAction.next,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              decoration: const InputDecoration(labelText: 'Назва *'),
              validator: Validators.notEmpty('Введіть назву витрати'),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    decoration: const InputDecoration(
                      labelText: 'Сума *',
                      suffixText: 'грн',
                    ),
                    validator: Validators.amount,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: _pickDate,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Дата',
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      child: Text(formatDate(_date)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<ExpenseCategory>(
                    initialValue: _category,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Категорія'),
                    items: [
                      for (final category in ExpenseCategory.values)
                        DropdownMenuItem(
                          value: category,
                          child: Row(
                            children: [
                              Icon(category.icon, size: 20),
                              const SizedBox(width: AppSpacing.sm),
                              Flexible(
                                child: Text(
                                  category.label,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                    onChanged: (value) =>
                        setState(() => _category = value ?? _category),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _payerId,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Хто оплатив'),
                    items: [
                      for (final member in _members)
                        DropdownMenuItem(
                          value: member.id,
                          child: Text(
                            member.shortLabelFor(_userId),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (value) =>
                        setState(() => _payerId = value ?? _payerId),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Розподіл',
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SegmentedButton<SplitMethod>(
              segments: [
                for (final method in SplitMethod.values)
                  ButtonSegment(value: method, label: Text(method.label)),
              ],
              selected: {_method},
              onSelectionChanged: (selection) => _changeMethod(selection.first),
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final member in _members) _buildParticipant(member, shares),
            if (_method == SplitMethod.amounts) _buildAmountsStatus(theme),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _commentController,
              maxLength: 300,
              minLines: 1,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Коментар',
                hintText: 'Необов\'язково',
              ),
            ),
            if (isEditing) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Після збереження частки та баланси буде перераховано',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            PrimaryButton(
              label: isEditing ? 'Зберегти зміни' : 'Додати витрату',
              isLoading: isSaving,
              onPressed: isSaving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildParticipant(Member member, Map<String, int> shares) {
    final theme = Theme.of(context);
    final isSelected = _selected.contains(member.id);
    final share = shares[member.id];
    final shareText = Text(
      isSelected && share != null ? formatMoney(share) : '—',
      style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
    );

    final Widget trailing = switch (_method) {
      SplitMethod.equal => shareText,
      SplitMethod.amounts => SizedBox(
        width: 120,
        child: _SplitField(
          controller: _amountControllers[member.id]!,
          enabled: isSelected,
          suffix: 'грн',
          decimal: true,
          onChanged: () => setState(() {}),
        ),
      ),
      SplitMethod.shares => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 64,
            child: _SplitField(
              controller: _weightControllers[member.id]!,
              enabled: isSelected,
              onChanged: () => setState(() {}),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          SizedBox(
            width: 92,
            child: Align(alignment: Alignment.centerRight, child: shareText),
          ),
        ],
      ),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Checkbox(
            value: isSelected,
            onChanged: (value) => _toggleMember(member.id, value ?? false),
          ),
          MemberAvatar(
            member: member,
            isCurrentUser: member.id == _userId,
            radius: 16,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _method == SplitMethod.equal
                  ? member.labelFor(_userId)
                  : member.shortLabelFor(_userId),
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: isSelected ? null : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          trailing,
        ],
      ),
    );
  }

  Widget _buildAmountsStatus(ThemeData theme) {
    final distributed = _split.values.fold(0, (sum, value) => sum + value);
    final difference = _amount - distributed;
    final isBalanced = difference == 0 && _amount > 0;
    final colors = theme.colorScheme;
    final color = isBalanced ? colors.positive : colors.error;
    final details = difference > 0
        ? ' · залишилось ${formatMoney(difference)}'
        : difference < 0
        ? ' · перевищено на ${formatMoney(-difference)}'
        : '';

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Row(
        children: [
          Icon(isBalanced ? Icons.check_circle : Icons.error, color: color),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Розподілено ${formatMoney(distributed)} з '
              '${formatMoney(_amount)}$details',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isBalanced ? colors.onSurfaceVariant : colors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SplitField extends StatelessWidget {
  const _SplitField({
    required this.controller,
    required this.enabled,
    required this.onChanged,
    this.suffix,
    this.decimal = false,
  });

  final TextEditingController controller;
  final bool enabled;
  final VoidCallback onChanged;
  final String? suffix;
  final bool decimal;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      textAlign: TextAlign.end,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      decoration: InputDecoration(
        isDense: true,
        suffixText: suffix,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),
      onChanged: (_) => onChanged(),
    );
  }
}
