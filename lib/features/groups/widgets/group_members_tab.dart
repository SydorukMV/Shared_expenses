import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../domain/group_summary.dart';
import '../bloc/group_form_bloc.dart';
import 'add_member_dialog.dart';

class GroupMembersTab extends StatelessWidget {
  const GroupMembersTab({
    super.key,
    required this.summary,
    required this.currentUserId,
  });

  final GroupSummary summary;
  final String currentUserId;

  Future<void> _addMember(BuildContext context) async {
    final group = summary.group;
    final member = await showAddMemberDialog(context, existing: group.members);
    if (member == null || !context.mounted) return;
    context.read<GroupFormBloc>().add(
      GroupUpdateRequested(
        group: group.copyWith(members: [...group.members, member]),
        original: group,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final secondaryStyle = theme.textTheme.bodySmall?.copyWith(
      color: colors.onSurfaceVariant,
    );

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        for (final item in summary.balances)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: MemberAvatar(
              member: item.member,
              isCurrentUser: item.member.id == currentUserId,
            ),
            title: Text(item.member.labelFor(currentUserId)),
            subtitle: Text(
              'сплачено ${formatMoney(item.paid)}\n'
              'частка ${formatMoney(item.share)}',
              style: secondaryStyle,
            ),
            isThreeLine: true,
            trailing: Text(
              formatMoney(item.balance, signed: true),
              style: theme.textTheme.titleMedium?.copyWith(
                color: colors.balanceColor(item.balance),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        BlocSelector<GroupFormBloc, GroupFormState, bool>(
          selector: (state) => state.isSubmitting(GroupFormAction.update),
          builder: (context, isSaving) => OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              shape: const StadiumBorder(),
            ),
            onPressed: isSaving ? null : () => _addMember(context),
            icon: isSaving
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.person_add),
            label: const Text('Додати учасника'),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const InfoBanner(
          text:
              'Баланс = сплачено − частка у витратах. «+» — учаснику винні, '
              '«−» — учасник винен.',
        ),
      ],
    );
  }
}
