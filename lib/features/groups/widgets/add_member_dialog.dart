import 'package:flutter/material.dart';

import '../../../core/utils/input_formatters.dart';
import '../../../core/utils/unique_id.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/member.dart';

String? validateNewMember(String? value, List<Member> existing) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'Введіть email або ім\'я учасника';
  if (text.contains('@')) {
    final emailError = Validators.email(text);
    if (emailError != null) return emailError;
  } else if (text.length < 2) {
    return 'Ім\'я має містити щонайменше 2 символи';
  }
  final lower = text.toLowerCase();
  final isDuplicate = existing.any(
    (member) =>
        member.name.toLowerCase() == lower ||
        member.email?.toLowerCase() == lower,
  );
  return isDuplicate ? 'Цей учасник уже є в групі' : null;
}

Member createMember(String value) {
  final text = value.trim();
  final isEmail = text.contains('@');
  return Member(
    id: createUniqueId(),
    name: isEmail ? text.split('@').first : text,
    email: isEmail ? text : null,
  );
}

Future<Member?> showAddMemberDialog(
  BuildContext context, {
  required List<Member> existing,
}) {
  return showDialog<Member>(
    context: context,
    builder: (_) => _AddMemberDialog(existing: existing),
  );
}

class _AddMemberDialog extends StatefulWidget {
  const _AddMemberDialog({required this.existing});

  final List<Member> existing;

  @override
  State<_AddMemberDialog> createState() => _AddMemberDialogState();
}

class _AddMemberDialogState extends State<_AddMemberDialog> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(createMember(_controller.text));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: const Icon(Icons.person_add),
      title: const Text('Додати учасника'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.done,
          autocorrect: false,
          inputFormatters: [InputFormatters.emailOrName],
          decoration: const InputDecoration(
            labelText: 'Email або ім\'я',
            helperText:
                'Зареєстровані користувачі, додані за email, побачать групу '
                'у своєму списку',
            helperMaxLines: 2,
          ),
          validator: (value) => validateNewMember(value, widget.existing),
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Скасувати'),
        ),
        TextButton(onPressed: _submit, child: const Text('Додати')),
      ],
    );
  }
}
