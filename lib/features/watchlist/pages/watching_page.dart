
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../market/models/stock_quote.dart';
import '../bloc/watchlist_bloc.dart';
import '../bloc/watchlist_event.dart';
import '../bloc/watchlist_state.dart';

class WatchlistPage extends StatelessWidget {
  const WatchlistPage({super.key});

  String formatPrice(int paise) {
    final rupees = paise ~/ 100;
    final cents = (paise % 100).toString().padLeft(2, '0');
    return '₹$rupees.$cents';
  }

  void _createWatchlist(BuildContext context) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Create Watchlist'),
          content: TextField(
            controller: controller,
            autofocus: true,
            maxLength: 30,
            decoration: const InputDecoration(
              hintText: 'Enter watchlist name',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = controller.text.trim();

                if (name.isEmpty) return;

                context.read<WatchlistBloc>().add(
                  CreateWatchlist(name),
                );

                Navigator.pop(dialogContext);
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    ).then((_) => controller.dispose());
  }

  void _addStock(
      BuildContext context,
      WatchlistLoaded state,
      ) {
    final existing = state.selectedWatchlist.symbols;

    final available = state.quotes
        .where((stock) => !existing.contains(stock.symbol))
        .toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: SizedBox(
            height: 450,
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Add Stock',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  child: available.isEmpty
                      ? const Center(
                    child: Text('All available stocks are added'),
                  )
                      : ListView.builder(
                    itemCount: available.length,
                    itemBuilder: (_, index) {
                      final stock = available[index];

                      return ListTile(
                        title: Text(stock.symbol),
                        subtitle: Text(stock.name),
                        trailing: const Icon(Icons.add),
                        onTap: () {
                          context.read<WatchlistBloc>().add(
                            AddSymbolToWatchlist(
                              stock.symbol,
                            ),
                          );

                          Navigator.pop(sheetContext);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openStockTicket(
      BuildContext context,
      StockQuote stock,
      ) {
    Navigator.pushNamed(
      context,
      '/trading',
      arguments: stock.symbol,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Watchlists',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Create watchlist',
            onPressed: () => _createWatchlist(context),
            icon: const Icon(Icons.playlist_add),
          ),
          IconButton(
            icon: const Icon(Icons.account_balance_wallet),
            tooltip: 'My Holdings',
            onPressed: () {
              Navigator.pushNamed(context, '/holdings');
            },
          ),
        ],
      ),
      body: BlocBuilder<WatchlistBloc, WatchlistState>(
        builder: (context, state) {
          if (state is WatchlistLoading ||
              state is WatchlistInitial) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is WatchlistError) {
            return Center(child: Text(state.message));
          }

          if (state is! WatchlistLoaded) {
            return const SizedBox.shrink();
          }

          final selected = state.selectedWatchlist;

          final quoteMap = {
            for (final quote in state.quotes)
              quote.symbol: quote,
          };

          final stocks = selected.symbols
              .map((symbol) => quoteMap[symbol])
              .whereType<StockQuote>()
              .toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: state.selectedWatchlistId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Select Watchlist',
                          border: OutlineInputBorder(),
                        ),
                        items: state.watchlists.map((list) {
                          return DropdownMenuItem(
                            value: list.id,
                            child: Text(list.name),
                          );
                        }).toList(),
                        onChanged: (id) {
                          if (id != null) {
                            context.read<WatchlistBloc>().add(
                              SelectWatchlist(id),
                            );
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    IconButton.filled(
                      tooltip: 'Add stock',
                      onPressed: () => _addStock(context, state),
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${stocks.length} Stocks',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      'Drag to reorder',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: stocks.isEmpty
                    ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.star_border,
                        size: 48,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 12),
                      Text('Your watchlist is empty'),
                      Text(
                        'Add stocks to start tracking prices',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                )
                    : ReorderableListView.builder(
                  padding: const EdgeInsets.only(bottom: 16),
                  itemCount: stocks.length,
                  onReorder: (oldIndex, newIndex) {
                    context.read<WatchlistBloc>().add(
                      ReorderWatchlistSymbols(
                        oldIndex: oldIndex,
                        newIndex: newIndex,
                      ),
                    );
                  },
                  itemBuilder: (context, index) {
                    final stock = stocks[index];
                    final change = stock.changePercentage;
                    final positive = change >= 0;

                    return ListTile(
                      key: ValueKey(stock.symbol),
                      onTap: () => _openStockTicket(
                        context,
                        stock,
                      ),
                      leading: const Icon(Icons.drag_indicator),
                      title: Text(
                        stock.symbol,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(stock.name),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                formatPrice(stock.pricePaise),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${positive ? '+' : ''}${change.toStringAsFixed(2)}%',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: positive
                                      ? Colors.greenAccent
                                      : Colors.redAccent,
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            tooltip: 'Remove stock',
                            icon: const Icon(
                              Icons.close,
                              size: 18,
                            ),
                            onPressed: () {
                              context.read<WatchlistBloc>().add(
                                RemoveSymbolFromWatchlist(
                                  stock.symbol,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
