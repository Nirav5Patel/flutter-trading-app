
import 'package:equatable/equatable.dart';

import '../models/stock_quote.dart';

abstract class MarketState extends Equatable {
  const MarketState();

  @override
  List<Object?> get props => [];
}

class MarketInitial extends MarketState {}

class MarketLoading extends MarketState {}

class MarketLoaded extends MarketState {
  final List<StockQuote> quotes;

  const MarketLoaded(this.quotes);

  @override
  List<Object?> get props => [quotes];
}

class MarketError extends MarketState {
  final String message;

  const MarketError(this.message);

  @override
  List<Object?> get props => [message];
}
