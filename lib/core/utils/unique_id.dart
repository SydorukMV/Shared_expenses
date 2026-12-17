var _counter = 0;

String createUniqueId() {
  final time = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
  return '$time${(_counter++).toRadixString(36)}';
}
