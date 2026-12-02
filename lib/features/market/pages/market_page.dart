
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/market_bloc.dart';
import '../bloc/market_state.dart';
import '../models/stock_quote.dart';

class MarketPage extends StatelessWidget {
  const MarketPage({super.key});

  String formatPrice(int paise) {
    final rupees = paise ~/ 100;
    final cents = (paise % 100).toString().padLeft(2, '0');

    return '₹$rupees.$cents';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Market Watch',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Row(
              children: [
                Icon(Icons.circle, color: Colors.green, size: 10),
                SizedBox(width: 6),
                Text('LIVE'),
              ],
            ),
          ),
        ],
      ),
      body: BlocBuilder<MarketBloc, MarketState>(
        builder: (context, state) {
          if (state is MarketLoading ||
              state is MarketInitial) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is MarketError) {
            return Center(child: Text(state.message));
          }

          if (state is MarketLoaded) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Indian Equity Market',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    itemCount: state.quotes.length,
                    separatorBuilder: (_, __) =>
                    const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final stock = state.quotes[index];

                      return _StockTile(
                        stock: stock,
                        price: formatPrice(stock.pricePaise),
                        change: stock.changePercentage,
                      );
                    },
                  ),
                ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _StockTile extends StatelessWidget {
  final StockQuote stock;
  final String price;
  final double change;

  const _StockTile({
    required this.stock,
    required this.price,
    required this.change,
  });

  @override
  Widget build(BuildContext context) {
    final isPositive = change >= 0;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 5,
      ),
      title: Text(
        stock.symbol,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(stock.name),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            price,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            '${isPositive ? '+' : ''}${change.toStringAsFixed(2)}%',
            style: TextStyle(
              color: isPositive
                  ? Colors.greenAccent
                  : Colors.redAccent,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
