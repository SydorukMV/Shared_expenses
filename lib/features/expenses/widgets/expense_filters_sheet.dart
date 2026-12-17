import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/expense_category.dart';
import '../../../data/models/member.dart';
import '../models/expense_filter.dart';

Future<ExpenseFilter?> showExpenseFiltersSheet(
  BuildContext context, {
  required ExpenseFilter filter,
  required List<Member> members,
  required String currentUserId,
  required int maxAmount,
}) {
  return showModalBottomSheet<ExpenseFilter>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _ExpenseFiltersSheet(
      initialFilter: filter,
      members: members,
      currentUserId: currentUserId,
      maxAmount: maxAmount,
    ),
  );
}

class _ExpenseFiltersSheet extends StatefulWidget {
  const _ExpenseFiltersSheet({
    required this.initialFilter,
    required this.members,
    required this.currentUserId,
    required this.maxAmount,
  });

  final ExpenseFilter initialFilter;
  final List<Member> members;
  final String currentUserId;
  final int maxAmount;

  @override
  State<_ExpenseFiltersSheet> createState() => _ExpenseFiltersSheetState();
}

class _ExpenseFiltersSheetState extends State<_ExpenseFiltersSheet> {
  static const _amountStep = 100000;

  late ExpenseFilter _filter = widget.initialFilter;

  double get _sliderMax {
    final steps = (widget.maxAmount / _amountStep).ceil().clamp(1, 1000);
    return (steps * _amountStep).toDouble();
  }

  RangeValues get _amountRange => RangeValues(
    (_filter.minAmount ?? 0).toDouble().clamp(0, _sliderMax),
    (_filter.maxAmount ?? _sliderMax).toDouble().clamp(0, _sliderMax),
  );

  void _selectPeriod(ExpensePeriod period, bool selected) {
    if (period == ExpensePeriod.custom && selected) {
      _pickCustomRange();
      return;
    }
    setState(() {
      _filter = _filter.copyWith(
        period: () => selected ? period : null,
        customRange: () => null,
      );
    });
  }

  Future<void> _pickCustomRange() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateUtils.addDaysToDate(now, 365),
      initialDateRange:
          _filter.dateRange(now) ??
          DateTimeRange(start: DateUtils.addDaysToDate(now, -30), end: now),
    );
    if (range == null || !mounted) return;
    setState(() {
      _filter = _filter.copyWith(
        period: () => ExpensePeriod.custom,
        customRange: () => range,
      );
    });
  }

  void _toggleCategory(ExpenseCategory category, bool selected) {
    final categories = {..._filter.categories};
    selected ? categories.add(category) : categories.remove(category);
    setState(() => _filter = _filter.copyWith(categories: categories));
  }

  void _changeAmount(RangeValues values) {
    final max = _sliderMax;
    setState(() {
      _filter = _filter.copyWith(
        minAmount: () => values.start <= 0 ? null : values.start.round(),
        maxAmount: () => values.end >= max ? null : values.end.round(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sectionStyle = theme.textTheme.titleSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      fontWeight: FontWeight.w600,
    );
    final range = _filter.dateRange(DateTime.now());
    final amountRange = _amountRange;
    final divisions = (_sliderMax / _amountStep).round();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: Text('Фільтри', style: theme.textTheme.headlineSmall),
              ),
              TextButton(
                onPressed: () =>
                    setState(() => _filter = const ExpenseFilter()),
                child: const Text('Скинути'),
              ),
            ],
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: _buildFilters(
              theme,
              sectionStyle,
              range,
              amountRange,
              divisions,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: PrimaryButton(
            label: 'Застосувати',
            onPressed: () => Navigator.of(context).pop(_filter),
          ),
        ),
      ],
    );
  }

  Widget _buildFilters(
    ThemeData theme,
    TextStyle? sectionStyle,
    DateTimeRange? range,
    RangeValues amountRange,
    int divisions,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.sm),
        Text('Період', style: sectionStyle),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            for (final period in ExpensePeriod.values)
              ChoiceChip(
                label: Text(period.label),
                selected: _filter.period == period,
                onSelected: (selected) => _selectPeriod(period, selected),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: _pickCustomRange,
          child: InputDecorator(
            decoration: const InputDecoration(
              labelText: 'Дати',
              suffixIcon: Icon(Icons.calendar_today),
            ),
            child: Text(
              range == null
                  ? 'Увесь час'
                  : '${formatDate(range.start)} – ${formatDate(range.end)}',
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text('Категорія', style: sectionStyle),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            for (final category in ExpenseCategory.values)
              FilterChip(
                avatar: Icon(category.icon, size: 18),
                label: Text(category.label),
                selected: _filter.categories.contains(category),
                showCheckmark: false,
                onSelected: (selected) => _toggleCategory(category, selected),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        DropdownButtonFormField<String?>(
          key: ValueKey(_filter.memberId),
          initialValue: _filter.memberId,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Учасник'),
          items: [
            const DropdownMenuItem(value: null, child: Text('Усі учасники')),
            for (final member in widget.members)
              DropdownMenuItem(
                value: member.id,
                child: Row(
                  children: [
                    MemberAvatar(
                      member: member,
                      isCurrentUser: member.id == widget.currentUserId,
                      radius: 12,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Flexible(
                      child: Text(
                        member.labelFor(widget.currentUserId),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          onChanged: (value) =>
              setState(() => _filter = _filter.copyWith(memberId: () => value)),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(child: Text('Сума', style: sectionStyle)),
            Text(
              '${formatMoney(amountRange.start.round())} – '
              '${formatMoney(amountRange.end.round())}',
              style: theme.textTheme.titleSmall,
            ),
          ],
        ),
        RangeSlider(
          values: amountRange,
          max: _sliderMax,
          divisions: divisions,
          onChanged: _changeAmount,
        ),
        Text('Сортування', style: sectionStyle),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            for (final sort in ExpenseSort.values)
              ChoiceChip(
                label: Text(sort.label),
                selected: _filter.sort == sort,
                onSelected: (_) =>
                    setState(() => _filter = _filter.copyWith(sort: sort)),
              ),
          ],
        ),
      ],
    );
  }
}
