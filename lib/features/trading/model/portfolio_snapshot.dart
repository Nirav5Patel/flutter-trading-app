import 'trade_order.dart';

class HoldingPosition {
  final int quantity;
  final int averageCostPaise;

  const HoldingPosition({
    required this.quantity,
    required this.averageCostPaise,
  });

  Map<String, dynamic> toJson() => {
    'quantity': quantity,
    'averageCostPaise': averageCostPaise,
  };

  factory HoldingPosition.fromJson(Map<String, dynamic> json) {
    return HoldingPosition(
      quantity: (json['quantity'] as num).toInt(),
      averageCostPaise: (json['averageCostPaise'] as num).toInt(),
    );
  }
}

class PortfolioSnapshot {
  final int cashBalancePaise;
  final Map<String, HoldingPosition> holdings;
  final List<TradeOrder> orders;
  final int realizedPnlPaise;

  const PortfolioSnapshot({
    required this.cashBalancePaise,
    required this.holdings,
    required this.orders,
    this.realizedPnlPaise = 0,
  });

  int quantityOf(String symbol) {
    return holdings[symbol]?.quantity ?? 0;
  }

  int averageCostOf(String symbol) {
    return holdings[symbol]?.averageCostPaise ?? 0;
  }

  Map<String, dynamic> toJson() {
    return {
      'cashBalancePaise': cashBalancePaise,
      'holdings': holdings.map(
            (key, value) => MapEntry(key, value.toJson()),
      ),
      'orders': orders.map((e) => e.toJson()).toList(),
      'realizedPnlPaise': realizedPnlPaise,
    };
  }

  factory PortfolioSnapshot.fromJson(Map<String, dynamic> json) {
    final rawHoldings =
    Map<String, dynamic>.from(json['holdings'] as Map);

    final parsedHoldings = <String, HoldingPosition>{};

    for (final entry in rawHoldings.entries) {
      final value = entry.value;

      // Supports older saved portfolios where holdings were stored
      // as simple quantities instead of HoldingPosition objects.
      if (value is num) {
        parsedHoldings[entry.key] = HoldingPosition(
          quantity: value.toInt(),
          averageCostPaise: 0,
        );
      } else {
        parsedHoldings[entry.key] = HoldingPosition.fromJson(
          Map<String, dynamic>.from(value as Map),
        );
      }
    }

    return PortfolioSnapshot(
      cashBalancePaise: (json['cashBalancePaise'] as num).toInt(),
      holdings: parsedHoldings,
      orders: (json['orders'] as List<dynamic>? ?? [])
          .map((e) => TradeOrder.fromJson(
        Map<String, dynamic>.from(e as Map),
      ))
          .toList(),
      realizedPnlPaise:
      (json['realizedPnlPaise'] as num?)?.toInt() ?? 0,
    );
  }
}
