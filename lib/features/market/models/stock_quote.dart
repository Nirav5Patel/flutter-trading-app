class StockQuote {
  final String symbol;
  final String name;
  final int pricePaise;
  final int previousClosePaise;
  final DateTime updatedAt;

  const StockQuote({
    required this.symbol,
    required this.name,
    required this.pricePaise,
    required this.previousClosePaise,
    required this.updatedAt,
  });

  int get changePaise => pricePaise - previousClosePaise;

  double get changePercentage {
    if (previousClosePaise == 0) return 0;

    return (changePaise / previousClosePaise) * 100;
  }

  StockQuote copyWith({
    int? pricePaise,
    DateTime? updatedAt,
  }) {
    return StockQuote(
      symbol: symbol,
      name: name,
      pricePaise: pricePaise ?? this.pricePaise,
      previousClosePaise: previousClosePaise,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
