
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/trade_bloc.dart';
import '../bloc/trade_state.dart';
import '../model/trade_order.dart';

class OrderHistoryPage extends StatelessWidget {
  const OrderHistoryPage({super.key});

  String formatMoney(int paise) {
    return '₹${(paise / 100).toStringAsFixed(2)}';
  }

  String formatDate(DateTime date) {
    final local = date.toLocal();

    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year;

    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');

    return '$day/$month/$year  $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order History'),
      ),
      body: BlocBuilder<TradeBloc, TradeState>(
        builder: (context, state) {
          if (state is TradeInitial || state is TradeLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final orders = switch (state) {
            TradeLoaded(:final portfolio) => portfolio.orders,
            TradeSuccess(:final portfolio) => portfolio.orders,
            TradeFailure(:final portfolio) => portfolio?.orders ?? [],
            _ => [],
          };

          if (orders.isEmpty) {
            return const Center(
              child: Text('No transactions yet.'),
            );
          }

          final sortedOrders = [...orders];

          sortedOrders.sort((a, b) {
            return b.executedAt.compareTo(a.executedAt);
          });

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: sortedOrders.length,
            separatorBuilder: (_, __) =>
            const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final order = sortedOrders[index];

              final isBuy = order.side == TradeSide.buy;

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                isBuy
                                    ? Icons.arrow_downward
                                    : Icons.arrow_upward,
                                color: isBuy
                                    ? Colors.green
                                    : Colors.red,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                order.symbol,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            isBuy ? 'BUY' : 'SELL',
                            style: TextStyle(
                              color: isBuy
                                  ? Colors.green
                                  : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      _detailRow(
                        'Quantity',
                        '${order.quantity}',
                      ),
                      _detailRow(
                        'Execution price',
                        formatMoney(order.pricePaise),
                      ),
                      _detailRow(
                        'Total amount',
                        formatMoney(order.totalPaise),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        formatDate(order.executedAt),
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.grey),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
