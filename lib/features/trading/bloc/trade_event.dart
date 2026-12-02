
import 'package:equatable/equatable.dart';

import '../model/trade_order.dart';

abstract class TradeEvent extends Equatable {
  const TradeEvent();

  @override
  List<Object?> get props => [];
}

class TradeStarted extends TradeEvent {
  const TradeStarted();
}

class SubmitTradeOrder extends TradeEvent {
  final String symbol;
  final TradeSide side;
  final int quantity;
  final int pricePaise;

  const SubmitTradeOrder({
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.pricePaise,
  });

  @override
  List<Object?> get props => [
    symbol,
    side,
    quantity,
    pricePaise,
  ];
}
