
import 'package:equatable/equatable.dart';

import '../models/stock_quote.dart';

abstract class MarketEvent extends Equatable {
  const MarketEvent();

  @override
  List<Object?> get props => [];
}

class MarketStarted extends MarketEvent {
  const MarketStarted();
}

class MarketQuotesReceived extends MarketEvent {
  final List<StockQuote> quotes;

  const MarketQuotesReceived(this.quotes);

  @override
  List<Object?> get props => [quotes];
}
