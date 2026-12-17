import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/snackbars.dart';
import '../../../domain/group_summary.dart';
import '../bloc/group_form_bloc.dart';
import '../bloc/groups_bloc.dart';
import '../widgets/group_expenses_tab.dart';
import '../widgets/group_members_tab.dart';
import '../widgets/group_settlements_tab.dart';

class GroupScreen extends StatefulWidget {
  const GroupScreen({super.key, required this.groupId});

  final String groupId;

  @override
  State<GroupScreen> createState() => _GroupScreenState();
}

class _GroupScreenState extends State<GroupScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 3,
    vsync: this,
  )..addListener(_onTabChanged);

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GroupFormBloc(
        groupsRepository: context.read(),
        usersRepository: context.read(),
      ),
      child: BlocListener<GroupFormBloc, GroupFormState>(
        listener: (context, state) {
          if (state is GroupFormSuccess) {
            showAppSnackBar(context, 'Учасника додано до групи');
          } else if (state is GroupFormFailure) {
            showAppSnackBar(context, state.message, isError: true);
          }
        },
        child: _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    return BlocBuilder<GroupsBloc, GroupsState>(
      buildWhen: (previous, current) =>
          current.summaryById(widget.groupId) != null,
      builder: (context, state) {
        final summary = state.summaryById(widget.groupId);
        if (summary == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: state.isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Групу не знайдено'),
            ),
          );
        }
        return _buildGroup(context, summary, state.currentUserId);
      },
    );
  }

  Widget _buildGroup(
    BuildContext context,
    GroupSummary summary,
    String userId,
  ) {
    final navigator = Navigator.of(context);
    final groupId = summary.group.id;
    final myBalance = summary.balanceOf(userId);

    return Scaffold(
      appBar: AppBar(
        title: Text(summary.group.name),
        actions: [
          IconButton(
            tooltip: 'Редагувати групу',
            icon: const Icon(Icons.edit),
            onPressed: () =>
                navigator.pushNamed(AppRoutes.editGroup, arguments: groupId),
          ),
        ],
      ),
      floatingActionButton: _tabController.index == 0
          ? FloatingActionButton.extended(
              onPressed: () =>
                  navigator.pushNamed(AppRoutes.newExpense, arguments: groupId),
              icon: const Icon(Icons.add),
              label: const Text('Витрата'),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'Загальні витрати',
                    value: formatMoney(summary.total),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _StatCard(
                    label: 'Мій баланс',
                    value: formatMoney(myBalance, signed: true),
                    color: Theme.of(context).colorScheme
                        .balanceColor(myBalance),
                  ),
                ),
              ],
            ),
          ),
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'Витрати'),
              Tab(text: 'Учасники'),
              Tab(text: 'Розрахунки'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                GroupExpensesTab(summary: summary, currentUserId: userId),
                GroupMembersTab(summary: summary, currentUserId: userId),
                GroupSettlementsTab(summary: summary, currentUserId: userId),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
