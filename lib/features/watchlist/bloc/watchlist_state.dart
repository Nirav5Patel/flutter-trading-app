
import 'package:equatable/equatable.dart';

import '../../market/models/stock_quote.dart';
import '../models/watchlist_model.dart';

abstract class WatchlistState extends Equatable {
  const WatchlistState();

  @override
  List<Object?> get props => [];
}

class WatchlistInitial extends WatchlistState {}

class WatchlistLoading extends WatchlistState {}

class WatchlistLoaded extends WatchlistState {
  final List<WatchlistModel> watchlists;
  final String selectedWatchlistId;
  final List<StockQuote> quotes;

  const WatchlistLoaded({
    required this.watchlists,
    required this.selectedWatchlistId,
    required this.quotes,
  });

  WatchlistModel get selectedWatchlist {
    return watchlists.firstWhere(
          (item) => item.id == selectedWatchlistId,
    );
  }

  WatchlistLoaded copyWith({
    List<WatchlistModel>? watchlists,
    String? selectedWatchlistId,
    List<StockQuote>? quotes,
  }) {
    return WatchlistLoaded(
      watchlists: watchlists ?? this.watchlists,
      selectedWatchlistId:
      selectedWatchlistId ?? this.selectedWatchlistId,
      quotes: quotes ?? this.quotes,
    );
  }

  @override
  List<Object?> get props => [
    watchlists,
    selectedWatchlistId,
    quotes,
  ];
}

class WatchlistError extends WatchlistState {
  final String message;

  const WatchlistError(this.message);

  @override
  List<Object?> get props => [message];
}
