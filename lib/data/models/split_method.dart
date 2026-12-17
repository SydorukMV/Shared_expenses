enum SplitMethod {
  equal('Порівну', 'Розподіл порівну'),
  amounts('Сумами', 'Розподіл сумами'),
  shares('Частками', 'Розподіл частками');

  const SplitMethod(this.label, this.description);

  final String label;
  final String description;
}
