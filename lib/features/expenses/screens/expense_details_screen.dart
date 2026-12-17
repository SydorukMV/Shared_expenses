import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/snackbars.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/expense.dart';
import '../../../domain/group_summary.dart';
import '../../groups/bloc/groups_bloc.dart';
import '../bloc/expenses_bloc.dart';

class ExpenseDetailsScreen extends StatelessWidget {
  const ExpenseDetailsScreen({super.key, required this.expenseId});

  final String expenseId;

  Future<void> _delete(BuildContext context, Expense expense) async {
    final confirmed = await showConfirmDialog(
      context,
      icon: Icons.delete,
      title: 'Видалити витрату?',
      message:
          '«${expense.title}» на ${formatMoney(expense.amount)} буде видалено, '
          'а баланси учасників перераховано.',
      confirmLabel: 'Видалити',
    );
    if (!confirmed || !context.mounted) return;
    final expensesBloc = context.read<ExpensesBloc>()
      ..add(ExpenseDeleted(expense));
    showAppSnackBar(
      context,
      'Витрату «${expense.title}» видалено',
      action: SnackBarAction(
        label: 'Скасувати',
        onPressed: () => expensesBloc.add(ExpenseRestored(expense)),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GroupsBloc, GroupsState>(
      buildWhen: (previous, current) => current.findExpense(expenseId) != null,
      builder: (context, state) {
        final found = state.findExpense(expenseId);
        if (found == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Деталі витрати')),
            body: const Center(child: Text('Витрату не знайдено')),
          );
        }
        return _ExpenseDetailsView(
          summary: found.summary,
          expense: found.expense,
          currentUserId: state.currentUserId,
          onDelete: () => _delete(context, found.expense),
        );
      },
    );
  }
}

class _ExpenseDetailsView extends StatelessWidget {
  const _ExpenseDetailsView({
    required this.summary,
    required this.expense,
    required this.currentUserId,
    required this.onDelete,
  });

  final GroupSummary summary;
  final Expense expense;
  final String currentUserId;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final group = summary.group;
    final payer = group.memberById(expense.payerId);
    final shares = expense.shares;

    return Scaffold(
      appBar: AppBar(title: const Text('Деталі витрати')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Center(child: CategoryIcon(category: expense.category, size: 72)),
          const SizedBox(height: AppSpacing.md),
          Text(
            expense.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            formatMoney(expense.amount),
            textAlign: TextAlign.center,
            style: theme.textTheme.displaySmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${formatDate(expense.date)} · ${expense.category.label} · '
            '${group.name}',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: colors.surfaceContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                if (payer != null)
                  MemberAvatar(
                    member: payer,
                    isCurrentUser: payer.id == currentUserId,
                    radius: 24,
                  ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Платник',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        payer?.labelFor(currentUserId) ?? 'Колишній учасник',
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
                Text(
                  formatMoney(expense.amount),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SectionHeader(
            title:
                '${expense.splitMethod.description} · '
                '${formatMembers(shares.length)}',
          ),
          for (final MapEntry(key: memberId, value: share) in shares.entries)
            if (group.memberById(memberId) case final member?)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: MemberAvatar(
                  member: member,
                  isCurrentUser: member.id == currentUserId,
                ),
                title: Text(member.labelFor(currentUserId)),
                trailing: Text(
                  formatMoney(share),
                  style: theme.textTheme.bodyLarge,
                ),
              ),
          if (expense.comment.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            const SectionHeader(title: 'Коментар'),
            const SizedBox(height: AppSpacing.xs),
            Text(expense.comment, style: theme.textTheme.bodyLarge),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    shape: const StadiumBorder(),
                    foregroundColor: colors.error,
                    side: BorderSide(color: colors.error),
                  ),
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete),
                  label: const Text('Видалити'),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: PrimaryButton(
                  label: 'Редагувати',
                  icon: Icons.edit,
                  onPressed: () => Navigator.of(context)
                      .pushNamed(AppRoutes.editExpense, arguments: expense.id),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
