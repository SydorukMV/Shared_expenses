import 'package:flutter/material.dart';

import '../../data/models/member.dart';

class MemberAvatar extends StatelessWidget {
  const MemberAvatar({
    super.key,
    required this.member,
    this.isCurrentUser = false,
    this.radius = 20,
  });

  final Member member;
  final bool isCurrentUser;
  final double radius;

  static const _palette = [
    Color(0xFF1565C0),
    Color(0xFF283593),
    Color(0xFF7B1FA2),
    Color(0xFF5D4037),
    Color(0xFFAD1457),
    Color(0xFF455A64),
    Color(0xFFC25400),
    Color(0xFF2E7D32),
  ];

  Color _colorFor(ColorScheme colors) {
    if (isCurrentUser) return colors.primary;
    final hash = member.id.codeUnits.fold(
      0,
      (sum, unit) => (sum * 17 + unit) & 0x7fffffff,
    );
    return _palette[(hash ^ (hash >> 7)) % _palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: radius,
      backgroundColor: _colorFor(colors),
      foregroundColor: isCurrentUser ? colors.onPrimary : Colors.white,
      child: Text(
        member.initial,
        style: TextStyle(fontSize: radius * 0.8, fontWeight: FontWeight.w600),
      ),
    );
  }
}
