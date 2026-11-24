class FixedCost {
  const FixedCost({
    this.id,
    required this.name,
    required this.type,
    required this.amount,
  });

  final int? id;
  final String name;
  final String type;
  final int amount;
}

abstract final class FixedCostTypes {
  static const kos = 'kos';
  static const kiriman = 'kiriman';
  static const cicilan = 'cicilan';
  static const lainnya = 'lainnya';
}
