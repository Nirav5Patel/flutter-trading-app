
import 'package:equatable/equatable.dart';

import '../../market/models/stock_quote.dart';

abstract class WatchlistEvent extends Equatable {
  const WatchlistEvent();

  @override
  List<Object?> get props => [];
}

class WatchlistsStarted extends WatchlistEvent {
  const WatchlistsStarted();
}

class CreateWatchlist extends WatchlistEvent {
  final String name;

  const CreateWatchlist(this.name);

  @override
  List<Object?> get props => [name];
}

class SelectWatchlist extends WatchlistEvent {
  final String id;

  const SelectWatchlist(this.id);

  @override
  List<Object?> get props => [id];
}

class AddSymbolToWatchlist extends WatchlistEvent {
  final String symbol;

  const AddSymbolToWatchlist(this.symbol);

  @override
  List<Object?> get props => [symbol];
}

class RemoveSymbolFromWatchlist extends WatchlistEvent {
  final String symbol;

  const RemoveSymbolFromWatchlist(this.symbol);

  @override
  List<Object?> get props => [symbol];
}

class ReorderWatchlistSymbols extends WatchlistEvent {
  final int oldIndex;
  final int newIndex;

  const ReorderWatchlistSymbols({
    required this.oldIndex,
    required this.newIndex,
  });

  @override
  List<Object?> get props => [oldIndex, newIndex];
}

class WatchlistQuotesUpdated extends WatchlistEvent {
  final List<StockQuote> quotes;

  const WatchlistQuotesUpdated(this.quotes);

  @override
  List<Object?> get props => [quotes];
}
