
enum TradeSide { buy, sell }

class TradeOrder {
  final String id;
  final String symbol;
  final TradeSide side;
  final int quantity;
  final int pricePaise;
  final int totalPaise;
  final DateTime executedAt;

  const TradeOrder({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.pricePaise,
    required this.totalPaise,
    required this.executedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'symbol': symbol,
      'side': side.name,
      'quantity': quantity,
      'pricePaise': pricePaise,
      'totalPaise': totalPaise,
      'executedAt': executedAt.toIso8601String(),
    };
  }

  factory TradeOrder.fromJson(Map<String, dynamic> json) {
    return TradeOrder(
      id: json['id'] as String,
      symbol: json['symbol'] as String,
      side: TradeSide.values.firstWhere(
            (side) => side.name == json['side'],
      ),
      quantity: json['quantity'] as int,
      pricePaise: json['pricePaise'] as int,
      totalPaise: json['totalPaise'] as int,
      executedAt: DateTime.parse(json['executedAt'] as String),
    );
  }
}
