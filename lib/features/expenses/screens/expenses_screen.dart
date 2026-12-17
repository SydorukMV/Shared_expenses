import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/expense.dart';
import '../bloc/expenses_bloc.dart';
import '../widgets/expense_filter_chips.dart';
import '../widgets/expense_filters_sheet.dart';
import '../widgets/expense_list_entries.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openFilters(ExpensesState state) async {
    final filter = await showExpenseFiltersSheet(
      context,
      filter: state.filter,
      members: state.members,
      currentUserId: state.currentUserId,
      maxAmount: state.maxAmount,
    );
    if (filter != null && mounted) {
      context.read<ExpensesBloc>().add(ExpensesFilterChanged(filter));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<ExpensesBloc, ExpensesState>(
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            final expenses = state.visibleExpenses;
            final entries = buildExpenseEntries(
              expenses,
              groupByDay: state.filter.sort.groupsByDay,
            );

            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  floating: true,
                  snap: true,
                  toolbarHeight: 80,
                  titleSpacing: AppSpacing.md,
                  title: _buildSearchBar(state),
                ),
                if (state.filter.activeCount > 0)
                  SliverToBoxAdapter(
                    child: ExpenseFilterChips(
                      filter: state.filter,
                      members: state.members,
                      onChanged: (filter) => context.read<ExpensesBloc>().add(
                        ExpensesFilterChanged(filter),
                      ),
                    ),
                  ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.md,
                    0,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: _ResultsSummary(
                      expenses: expenses,
                      currentUserId: state.currentUserId,
                    ),
                  ),
                ),
                if (expenses.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: EmptyState(
                        icon: Icons.search_off,
                        title: 'Нічого не знайдено',
                        message: 'Змініть пошуковий запит або фільтри',
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      0,
                      AppSpacing.md,
                      AppSpacing.md,
                    ),
                    sliver: SliverList.builder(
                      itemCount: entries.length,
                      itemBuilder: (context, index) => switch (entries[index]) {
                        DayHeaderEntry(:final day) => DayHeader(day: day),
                        ExpenseEntry(:final expense) => _buildTile(
                          context,
                          state,
                          expense,
                        ),
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSearchBar(ExpensesState state) {
    final activeFilters = state.filter.activeCount;
    return SearchBar(
      controller: _searchController,
      hintText: 'Пошук витрат за назвою',
      leading: const Icon(Icons.search),
      trailing: [
        if (_searchController.text.isNotEmpty)
          IconButton(
            tooltip: 'Очистити',
            icon: const Icon(Icons.close),
            onPressed: () {
              _searchController.clear();
              context.read<ExpensesBloc>().add(const ExpensesQueryChanged(''));
            },
          ),
        IconButton(
          tooltip: 'Фільтри',
          icon: Badge(
            isLabelVisible: activeFilters > 0,
            label: Text('$activeFilters'),
            child: const Icon(Icons.tune),
          ),
          onPressed: () => _openFilters(state),
        ),
      ],
      elevation: const WidgetStatePropertyAll(0),
      onChanged: (value) =>
          context.read<ExpensesBloc>().add(ExpensesQueryChanged(value)),
    );
  }

  Widget _buildTile(
    BuildContext context,
    ExpensesState state,
    Expense expense,
  ) {
    final groupName = state.groupName(expense.groupId);
    return ExpenseTile(
      expense: expense,
      subtitle: state.filter.sort.groupsByDay
          ? groupName
          : '$groupName · ${formatShortDate(expense.date)}',
      myShare: expense.shareOf(state.currentUserId),
      onTap: () =>
          Navigator.of(context)
              .pushNamed(AppRoutes.expense, arguments: expense.id),
    );
  }
}

class _ResultsSummary extends StatelessWidget {
  const _ResultsSummary({required this.expenses, required this.currentUserId});

  final List<Expense> expenses;
  final String currentUserId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = expenses.fold(0, (sum, expense) => sum + expense.amount);
    final myTotal = expenses.fold(
      0,
      (sum, expense) => sum + expense.shareOf(currentUserId),
    );
    final found = pluralize(expenses.length, 'витрату', 'витрати', 'витрат');

    return Text(
      'Знайдено ${expenses.length} $found · ${formatMoney(total)} · '
      'моя частка ${formatMoney(myTotal)}',
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
