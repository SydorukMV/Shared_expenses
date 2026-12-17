import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/snackbars.dart';
import '../../../core/utils/unique_id.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/expense_category.dart';
import '../../../data/models/expense_group.dart';
import '../../../data/models/member.dart';
import '../../../domain/group_summary.dart';
import '../../profile/bloc/profile_bloc.dart';
import '../bloc/groups_bloc.dart';
import '../widgets/add_member_dialog.dart';

class GroupFormScreen extends StatefulWidget {
  const GroupFormScreen({super.key, this.groupId});

  final String? groupId;

  @override
  State<GroupFormScreen> createState() => _GroupFormScreenState();
}

class _GroupFormScreenState extends State<GroupFormScreen> {
  static const _categories = [
    ExpenseCategory.trip,
    ExpenseCategory.housing,
    ExpenseCategory.celebration,
    ExpenseCategory.groceries,
    ExpenseCategory.entertainment,
    ExpenseCategory.other,
  ];

  final _formKey = GlobalKey<FormState>();
  final _memberFormKey = GlobalKey<FormState>();
  late final GroupSummary? _summary;
  late final String _userId;
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  final _memberController = TextEditingController();
  late List<Member> _members;
  late ExpenseCategory _category;

  bool get _isEditing => _summary != null;

  @override
  void initState() {
    super.initState();
    final groupsState = context.read<GroupsBloc>().state;
    final groupId = widget.groupId;
    _summary = groupId == null ? null : groupsState.summaryById(groupId);
    _userId = groupsState.currentUserId;
    final group = _summary?.group;
    _nameController = TextEditingController(text: group?.name);
    _descriptionController = TextEditingController(text: group?.description);
    _category = group?.category ?? ExpenseCategory.trip;
    _members = group?.members ?? [_currentMember()];
  }

  Member _currentMember() {
    final user = context.read<ProfileBloc>().state.user;
    return Member(
      id: _userId,
      name: user?.displayName ?? 'Ви',
      email: user?.email,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _memberController.dispose();
    super.dispose();
  }

  void _addMember() {
    if (!_memberFormKey.currentState!.validate()) return;
    setState(() {
      _members = [..._members, createMember(_memberController.text)];
      _memberController.clear();
    });
  }

  void _removeMember(Member member) {
    final summary = _summary;
    if (summary != null && summary.isMemberInvolved(member.id)) {
      showAppSnackBar(
        context,
        'Не можна видалити учасника, який бере участь у витратах групи',
        isError: true,
      );
      return;
    }
    setState(() => _members = _members.where((m) => m != member).toList());
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final navigator = Navigator.of(context);
    final name = _nameController.text.trim();
    final description = _descriptionController.text.trim();
    final existing = _summary?.group;

    final group =
        existing?.copyWith(
          name: name,
          description: description,
          category: _category,
          members: _members,
        ) ??
        ExpenseGroup(
          id: createUniqueId(),
          name: name,
          description: description,
          category: _category,
          ownerId: _userId,
          members: _members,
          createdAt: DateTime.now(),
        );
    context.read<GroupsBloc>().add(GroupSaved(group));

    if (existing == null) {
      showAppSnackBar(context, 'Групу «$name» створено');
      navigator.pushReplacementNamed(AppRoutes.group, arguments: group.id);
    } else {
      showAppSnackBar(context, 'Зміни збережено');
      navigator.pop();
    }
  }

  Future<void> _delete() async {
    final group = _summary!.group;
    final confirmed = await showConfirmDialog(
      context,
      icon: Icons.delete,
      title: 'Видалити групу «${group.name}»?',
      message:
          'Усі витрати групи буде видалено для всіх учасників. '
          'Цю дію неможливо скасувати.',
      confirmLabel: 'Видалити',
    );
    if (!confirmed || !mounted) return;
    context.read<GroupsBloc>().add(GroupDeleted(group.id));
    showAppSnackBar(context, 'Групу «${group.name}» видалено');
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final ownerId = _summary?.group.ownerId ?? _userId;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Закрити',
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(_isEditing ? 'Редагування групи' : 'Нова група'),
      ),
      body: FormPageBody(
        children: [
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nameController,
                  maxLength: 40,
                  textInputAction: TextInputAction.next,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  decoration: const InputDecoration(
                    labelText: 'Назва групи *',
                    helperText: 'Обов\'язкове поле',
                  ),
                  validator: Validators.notEmpty('Введіть назву групи'),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _descriptionController,
                  maxLength: 200,
                  minLines: 1,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Опис'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('Категорія', style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final category in _categories)
                ChoiceChip(
                  avatar: Icon(category.icon, size: 18),
                  label: Text(category.label),
                  selected: category == _category,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _category = category),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Учасники · ${_members.length}',
            style: theme.textTheme.titleSmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          for (final member in _members)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: MemberAvatar(
                member: member,
                isCurrentUser: member.id == _userId,
              ),
              title: Text(member.labelFor(_userId)),
              subtitle: member.email == null ? null : Text(member.email!),
              trailing: member.id == ownerId
                  ? Text(
                      'власник',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    )
                  : IconButton(
                      tooltip: 'Видалити учасника',
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: () => _removeMember(member),
                    ),
            ),
          const SizedBox(height: AppSpacing.sm),
          Form(
            key: _memberFormKey,
            child: TextFormField(
              controller: _memberController,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: 'Додати учасника',
                hintText: 'Email або ім\'я',
                helperText:
                    'Зареєстрованих користувачів додавайте за email — вони '
                    'отримають запрошення',
                suffixIcon: IconButton(
                  tooltip: 'Додати',
                  icon: Icon(Icons.person_add, color: colors.primary),
                  onPressed: _addMember,
                ),
              ),
              validator: (value) => validateNewMember(value, _members),
              onFieldSubmitted: (_) => _addMember(),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          PrimaryButton(
            label: _isEditing ? 'Зберегти зміни' : 'Створити групу',
            onPressed: _save,
          ),
          if (_isEditing && ownerId == _userId) ...[
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                shape: const StadiumBorder(),
                foregroundColor: colors.error,
                side: BorderSide(color: colors.error),
              ),
              onPressed: _delete,
              icon: const Icon(Icons.delete),
              label: const Text('Видалити групу'),
            ),
          ],
        ],
      ),
    );
  }
}
