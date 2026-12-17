import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/widgets.dart';
import '../../expenses/bloc/expenses_bloc.dart';
import '../../groups/bloc/groups_bloc.dart';
import '../../profile/widgets/current_user_builder.dart';
import '../../shell/main_shell.dart';
import '../widgets/balance_summary_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenTab});

  final ValueChanged<MainTab> onOpenTab;
  static const _recentExpensesCount = 3;

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Головна'),
        actions: [
          CurrentUserBuilder(
            builder: (context, user) => Padding(
              padding: const EdgeInsets.only(right: AppSpacing.md),
              child: UserAvatar(
                initials: user.initials,
                photoUrl: user.photoUrl,
                onTap: () => onOpenTab(MainTab.profile),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => navigator.pushNamed(AppRoutes.newGroup),
        icon: const Icon(Icons.add),
        label: const Text('Нова група'),
      ),
      body: BlocBuilder<GroupsBloc, GroupsState>(
        builder: (context, groupsState) {
          if (groupsState.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final userId = groupsState.currentUserId;
          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              96,
            ),
            children: [
              BalanceSummaryCard(
                owedToMe: groupsState.owedToMe,
                iOwe: groupsState.iOwe,
              ),
              const SizedBox(height: AppSpacing.md),
              SectionHeader(
                title: 'Мої групи',
                actionLabel: 'Усі',
                onAction: () => onOpenTab(MainTab.groups),
              ),
              if (groupsState.summaries.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: Text(
                    'Створіть першу групу, щоб вести спільні витрати',
                  ),
                ),
              for (final summary in groupsState.summaries)
                GroupTile(
                  group: summary.group,
                  balance: summary.balanceOf(userId),
                  onTap: () => navigator.pushNamed(
                    AppRoutes.group,
                    arguments: summary.group.id,
                  ),
                ),
              const SizedBox(height: AppSpacing.sm),
              SectionHeader(
                title: 'Останні витрати',
                actionLabel: 'Усі',
                onAction: () => onOpenTab(MainTab.expenses),
              ),
              BlocBuilder<ExpensesBloc, ExpensesState>(
                builder: (context, expensesState) => Column(
                  children: [
                    for (final expense in expensesState.latestExpenses(
                      _recentExpensesCount,
                    ))
                      ExpenseTile(
                        expense: expense,
                        subtitle: expensesState.groupName(expense.groupId),
                        myShare: expense.shareOf(userId),
                        onTap: () => navigator.pushNamed(
                          AppRoutes.expense,
                          arguments: expense.id,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
