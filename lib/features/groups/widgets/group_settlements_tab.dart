import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/snackbars.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/member.dart';
import '../../../domain/group_summary.dart';
import '../bloc/groups_bloc.dart';

class GroupSettlementsTab extends StatelessWidget {
  const GroupSettlementsTab({
    super.key,
    required this.summary,
    required this.currentUserId,
  });

  final GroupSummary summary;
  final String currentUserId;

  Future<void> _settle(BuildContext context, Debt debt) async {
    final confirmed = await showConfirmDialog(
      context,
      icon: Icons.payments,
      title: 'Позначити борг оплаченим?',
      message:
          '${debt.from.labelFor(currentUserId)} → '
          '${debt.to.labelFor(currentUserId)}: ${formatMoney(debt.amount)}. '
          'Після підтвердження баланси обох учасників буде оновлено.',
      confirmLabel: 'Підтвердити',
    );
    if (!confirmed || !context.mounted) return;
    context.read<GroupsBloc>().add(
      GroupDebtSettled(groupId: summary.group.id, debt: debt),
    );
    showAppSnackBar(context, 'Борг позначено оплаченим');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final owedToMe = summary.debts.where((debt) => debt.to.id == currentUserId);
    final iOwe = summary.debts.where((debt) => debt.from.id == currentUserId);
    final others = summary.debts.where(
      (debt) => debt.to.id != currentUserId && debt.from.id != currentUserId,
    );
    final transfers = summary.debts.length;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        const SectionHeader(title: 'Вам винні'),
        if (owedToMe.isEmpty)
          const _StatusRow(text: 'Вам ніхто не винен у цій групі'),
        for (final debt in owedToMe)
          _DebtCard(
            member: debt.from,
            caption: 'має повернути вам',
            amount: debt.amount,
            isIncoming: true,
            onSettle: () => _settle(context, debt),
          ),
        const SizedBox(height: AppSpacing.sm),
        const SectionHeader(title: 'Ви винні'),
        if (iOwe.isEmpty)
          const _StatusRow(text: 'Ви нікому не винні в цій групі'),
        for (final debt in iOwe)
          _DebtCard(
            member: debt.to,
            caption: 'ви маєте повернути',
            amount: debt.amount,
            isIncoming: false,
            onSettle: () => _settle(context, debt),
          ),
        if (others.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          const SectionHeader(title: 'Інші розрахунки'),
          for (final debt in others) _TransferRow(debt: debt),
        ],
        const SizedBox(height: AppSpacing.md),
        Text(
          transfers == 0
              ? 'Усі розрахунки в групі завершено.'
              : summary.pairwiseTransfers > transfers
              ? 'Кількість переказів зведено до мінімуму: '
                    '${_formatTransfers(transfers)} замість '
                    '${summary.pairwiseTransfers}.'
              : 'Для погашення всіх боргів потрібно '
                    '${_formatTransfers(transfers)}.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  static String _formatTransfers(int count) =>
      '$count ${pluralize(count, 'переказ', 'перекази', 'переказів')}';
}

class _DebtCard extends StatelessWidget {
  const _DebtCard({
    required this.member,
    required this.caption,
    required this.amount,
    required this.isIncoming,
    required this.onSettle,
  });

  final Member member;
  final String caption;
  final int amount;
  final bool isIncoming;
  final VoidCallback onSettle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            children: [
              MemberAvatar(member: member, radius: 24),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(member.name, style: theme.textTheme.titleMedium),
                    Text(
                      caption,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                formatMoney(amount),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: isIncoming ? colors.positive : colors.negative,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonalIcon(
              onPressed: onSettle,
              icon: const Icon(Icons.check),
              label: const Text('Позначити оплаченим'),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: theme.colorScheme.positive),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(text, style: theme.textTheme.bodyLarge)),
        ],
      ),
    );
  }
}

class _TransferRow extends StatelessWidget {
  const _TransferRow({required this.debt});

  final Debt debt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          MemberAvatar(member: debt.from, radius: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Icon(
              Icons.arrow_forward,
              size: 18,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          MemberAvatar(member: debt.to, radius: 16),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              '${debt.from.firstName} → ${debt.to.firstName}',
              style: theme.textTheme.bodyLarge,
            ),
          ),
          Text(
            formatMoney(debt.amount),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
