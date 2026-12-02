
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../market/data/mock_market_feed.dart';
import '../../market/models/stock_quote.dart';
import '../data/watchlist_repository.dart';
import '../models/watchlist_model.dart';
import 'watchlist_event.dart';
import 'watchlist_state.dart';

class WatchlistBloc extends Bloc<WatchlistEvent, WatchlistState> {
  final MockMarketFeed feed;
  final WatchlistRepository repository;

  StreamSubscription<List<StockQuote>>? _subscription;

  WatchlistBloc({
    required this.feed,
    required this.repository,
  }) : super(WatchlistInitial()) {
    on<WatchlistsStarted>(_onStarted);
    on<CreateWatchlist>(_onCreate);
    on<SelectWatchlist>(_onSelect);
    on<AddSymbolToWatchlist>(_onAdd);
    on<RemoveSymbolFromWatchlist>(_onRemove);
    on<ReorderWatchlistSymbols>(_onReorder);
    on<WatchlistQuotesUpdated>(_onQuotesUpdated);
  }

  Future<void> _onStarted(
      WatchlistsStarted event,
      Emitter<WatchlistState> emit,
      ) async {
    emit(WatchlistLoading());

    try {
      final data = await repository.load();

      List<WatchlistModel> watchlists;
      String selectedId;

      if (data == null) {
        final defaultList = WatchlistModel(
          id: 'default',
          name: 'My Watchlist',
          symbols: ['RELIANCE', 'TCS', 'INFY'],
        );

        watchlists = [defaultList];
        selectedId = defaultList.id;
      } else {
        watchlists = (data['watchlists'] as List)
            .map(
              (item) => WatchlistModel.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
            .toList();

        if (watchlists.isEmpty) {
          watchlists = [
            const WatchlistModel(
              id: 'default',
              name: 'My Watchlist',
              symbols: [],
            ),
          ];
        }

        selectedId = data['selectedId'] as String? ?? '';
        if (!watchlists.any((item) => item.id == selectedId)) {
          selectedId = watchlists.first.id;
        }
      }

      emit(
        WatchlistLoaded(
          watchlists: watchlists,
          selectedWatchlistId: selectedId,
          quotes: feed.currentQuotes,
        ),
      );

      await _save(watchlists, selectedId);

      _subscription ??= feed.quotes.listen((quotes) {
        if (!isClosed) {
          add(WatchlistQuotesUpdated(quotes));
        }
      });

      feed.start();
    } catch (e) {
      emit(WatchlistError(e.toString()));
    }
  }

  Future<void> _onCreate(
      CreateWatchlist event,
      Emitter<WatchlistState> emit,
      ) async {
    if (state is! WatchlistLoaded) return;

    final current = state as WatchlistLoaded;
    final name = event.name.trim();

    if (name.isEmpty) return;

    final list = WatchlistModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
      symbols: [],
    );

    final updated = [...current.watchlists, list];

    emit(
      current.copyWith(
        watchlists: updated,
        selectedWatchlistId: list.id,
      ),
    );

    await _save(updated, list.id);
  }

  Future<void> _onSelect(
      SelectWatchlist event,
      Emitter<WatchlistState> emit,
      ) async {
    if (state is! WatchlistLoaded) return;

    final current = state as WatchlistLoaded;

    if (!current.watchlists.any((e) => e.id == event.id)) return;

    emit(current.copyWith(selectedWatchlistId: event.id));

    await _save(current.watchlists, event.id);
  }

  Future<void> _onAdd(
      AddSymbolToWatchlist event,
      Emitter<WatchlistState> emit,
      ) async {
    if (state is! WatchlistLoaded) return;

    final current = state as WatchlistLoaded;
    final index = current.watchlists.indexWhere(
          (e) => e.id == current.selectedWatchlistId,
    );

    if (index == -1) return;

    if (!feed.currentQuotes.any((q) => q.symbol == event.symbol)) return;

    final selected = current.watchlists[index];

    if (selected.symbols.contains(event.symbol)) return;

    final updatedList = selected.copyWith(
      symbols: [...selected.symbols, event.symbol],
    );

    final updated = [...current.watchlists];
    updated[index] = updatedList;

    emit(current.copyWith(watchlists: updated));

    await _save(updated, current.selectedWatchlistId);
  }

  Future<void> _onRemove(
      RemoveSymbolFromWatchlist event,
      Emitter<WatchlistState> emit,
      ) async {
    if (state is! WatchlistLoaded) return;

    final current = state as WatchlistLoaded;
    final index = current.watchlists.indexWhere(
          (e) => e.id == current.selectedWatchlistId,
    );

    if (index == -1) return;

    final selected = current.watchlists[index];

    final updatedList = selected.copyWith(
      symbols: selected.symbols
          .where((symbol) => symbol != event.symbol)
          .toList(),
    );

    final updated = [...current.watchlists];
    updated[index] = updatedList;

    emit(current.copyWith(watchlists: updated));

    await _save(updated, current.selectedWatchlistId);
  }

  Future<void> _onReorder(
      ReorderWatchlistSymbols event,
      Emitter<WatchlistState> emit,
      ) async {
    if (state is! WatchlistLoaded) return;

    final current = state as WatchlistLoaded;
    final index = current.watchlists.indexWhere(
          (e) => e.id == current.selectedWatchlistId,
    );

    if (index == -1) return;

    final selected = current.watchlists[index];
    final symbols = [...selected.symbols];

    if (event.oldIndex < 0 ||
        event.oldIndex >= symbols.length ||
        event.newIndex < 0 ||
        event.newIndex > symbols.length) {
      return;
    }

    var newIndex = event.newIndex;

    if (event.oldIndex < newIndex) {
      newIndex--;
    }

    final symbol = symbols.removeAt(event.oldIndex);
    symbols.insert(newIndex, symbol);

    final updatedList = selected.copyWith(symbols: symbols);
    final updated = [...current.watchlists];
    updated[index] = updatedList;

    emit(current.copyWith(watchlists: updated));

    await _save(updated, current.selectedWatchlistId);
  }

  void _onQuotesUpdated(
      WatchlistQuotesUpdated event,
      Emitter<WatchlistState> emit,
      ) {
    if (state is! WatchlistLoaded) return;

    final current = state as WatchlistLoaded;
    final symbols = current.selectedWatchlist.symbols;

    // Rebuild only when a watched stock's price has changed.
    final oldPrices = {
      for (final quote in current.quotes)
        quote.symbol: quote.pricePaise,
    };

    final hasWatchedPriceChanged = event.quotes.any(
          (quote) =>
      symbols.contains(quote.symbol) &&
          oldPrices[quote.symbol] != quote.pricePaise,
    );

    if (hasWatchedPriceChanged) {
      emit(current.copyWith(quotes: event.quotes));
    }
  }

  Future<void> _save(
      List<WatchlistModel> watchlists,
      String selectedId,
      ) {
    return repository.save(
      watchlists: watchlists,
      selectedId: selectedId,
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
