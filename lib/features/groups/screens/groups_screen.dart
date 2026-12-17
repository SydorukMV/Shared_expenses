import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/widgets.dart';
import '../bloc/groups_bloc.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  final _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) _searchController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Пошук груп за назвою',
                  border: InputBorder.none,
                ),
                onChanged: (_) => setState(() {}),
              )
            : const Text('Групи'),
        actions: [
          IconButton(
            tooltip: _isSearching ? 'Закрити пошук' : 'Пошук',
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: _toggleSearch,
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
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == GroupsStatus.failure) {
            return const Center(
              child: EmptyState(
                icon: Icons.cloud_off,
                title: 'Не вдалося завантажити групи',
              ),
            );
          }
          final query = _searchController.text.trim().toLowerCase();
          final summaries = state.summaries
              .where(
                (summary) => summary.group.name.toLowerCase().contains(query),
              )
              .toList();
          if (summaries.isEmpty) {
            return Center(
              child: EmptyState(
                icon: query.isEmpty ? Icons.group_add : Icons.search_off,
                title: query.isEmpty ? 'Груп ще немає' : 'Нічого не знайдено',
                message: query.isEmpty
                    ? 'Створіть групу й додайте учасників, щоб вести спільні витрати'
                    : null,
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              96,
            ),
            itemCount: summaries.length + 1,
            itemBuilder: (context, index) {
              if (index == summaries.length) {
                return const InfoBanner(
                  text:
                      'Додатний баланс означає, що вам винні; від\'ємний — що ви '
                      'винні іншим учасникам групи.',
                );
              }
              final summary = summaries[index];
              return GroupCard(
                group: summary.group,
                total: summary.total,
                balance: summary.balanceOf(state.currentUserId),
                onTap: () => navigator.pushNamed(
                  AppRoutes.group,
                  arguments: summary.group.id,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
