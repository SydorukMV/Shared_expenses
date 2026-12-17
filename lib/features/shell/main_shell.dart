import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/services/analytics_service.dart';
import '../../core/utils/snackbars.dart';
import '../expenses/bloc/expenses_bloc.dart';
import '../expenses/screens/expenses_screen.dart';
import '../groups/bloc/groups_bloc.dart';
import '../groups/screens/groups_screen.dart';
import '../home/screens/home_screen.dart';
import '../profile/bloc/profile_bloc.dart';
import '../profile/screens/profile_screen.dart';

enum MainTab {
  home('Головна', Icons.home_outlined, Icons.home),
  groups('Групи', Icons.group_outlined, Icons.group),
  expenses('Витрати', Icons.receipt_long_outlined, Icons.receipt_long),
  profile('Профіль', Icons.account_circle_outlined, Icons.account_circle);

  const MainTab(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.userId});

  final String userId;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const _wideLayoutWidth = 840.0;

  MainTab _currentTab = MainTab.home;

  @override
  void initState() {
    super.initState();
    context.read<GroupsBloc>().add(GroupsSubscriptionRequested(widget.userId));
    context.read<ExpensesBloc>().add(
      ExpensesSubscriptionRequested(widget.userId),
    );
  }

  void _openTab(MainTab tab) {
    if (tab != _currentTab) {
      context.read<AnalyticsService>().logScreen(tab.name);
    }
    setState(() => _currentTab = tab);
  }

  @override
  Widget build(BuildContext context) {
    final content = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSpacing.contentMaxWidth),
        child: IndexedStack(
          index: _currentTab.index,
          children: [
            HomeScreen(onOpenTab: _openTab),
            const GroupsScreen(),
            const ExpensesScreen(),
            const ProfileScreen(),
          ],
        ),
      ),
    );

    return MultiBlocListener(
      listeners: [
        BlocListener<ProfileBloc, ProfileState>(
          listenWhen: (previous, current) =>
              previous.status != current.status &&
              (current.status == ProfileStatus.success ||
                  current.status == ProfileStatus.failure),
          listener: (context, state) => showAppSnackBar(
            context,
            state.message ?? '',
            isError: state.status == ProfileStatus.failure,
          ),
        ),
        BlocListener<GroupsBloc, GroupsState>(
          listenWhen: (previous, current) =>
              current.message != null && previous.message != current.message,
          listener: (context, state) =>
              showAppSnackBar(context, state.message!, isError: true),
        ),
        BlocListener<ExpensesBloc, ExpensesState>(
          listenWhen: (previous, current) =>
              current.message != null && previous.message != current.message,
          listener: (context, state) =>
              showAppSnackBar(context, state.message!, isError: true),
        ),
      ],
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < _wideLayoutWidth) {
            return Scaffold(
              body: content,
              bottomNavigationBar: NavigationBar(
                selectedIndex: _currentTab.index,
                onDestinationSelected: (index) =>
                    _openTab(MainTab.values[index]),
                destinations: [
                  for (final tab in MainTab.values)
                    NavigationDestination(
                      icon: Icon(tab.icon),
                      selectedIcon: Icon(tab.selectedIcon),
                      label: tab.label,
                    ),
                ],
              ),
            );
          }
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _currentTab.index,
                  onDestinationSelected: (index) =>
                      _openTab(MainTab.values[index]),
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    for (final tab in MainTab.values)
                      NavigationRailDestination(
                        icon: Icon(tab.icon),
                        selectedIcon: Icon(tab.selectedIcon),
                        label: Text(tab.label),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: content),
              ],
            ),
          );
        },
      ),
    );
  }
}
