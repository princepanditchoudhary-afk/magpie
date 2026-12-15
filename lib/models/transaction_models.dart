import 'wallet_models.dart';

enum TxnCategory {
  bill,
  stock,
  forex,
  crypto,
  income,
  usStock,
  mutualFund,
  etf,
  fno,
  commodity,
  subscription,
  magpiePay,
}

String categoryLabel(TxnCategory c) {
  switch (c) {
    case TxnCategory.bill:
      return 'Bill';
    case TxnCategory.stock:
      return 'Indian Stock';
    case TxnCategory.forex:
      return 'Forex';
    case TxnCategory.crypto:
      return 'Crypto';
    case TxnCategory.income:
      return 'Income';
    case TxnCategory.usStock:
      return 'US Stocks';
    case TxnCategory.mutualFund:
      return 'Mutual Funds';
    case TxnCategory.etf:
      return 'ETFs';
    case TxnCategory.fno:
      return 'F&O / Options';
    case TxnCategory.commodity:
      return 'Commodities';
    case TxnCategory.subscription:
      return 'Subscriptions';
    case TxnCategory.magpiePay:
      return 'Magpie Pay';
  }
}

String defaultIconFor(TxnCategory c) {
  switch (c) {
    case TxnCategory.bill:
      return 'receipt';
    case TxnCategory.stock:
      return 'stock';
    case TxnCategory.forex:
      return 'forex';
    case TxnCategory.crypto:
      return 'crypto';
    case TxnCategory.income:
      return 'income';
    case TxnCategory.usStock:
    case TxnCategory.mutualFund:
    case TxnCategory.etf:
    case TxnCategory.fno:
      return 'stock';
    case TxnCategory.commodity:
      return 'gold';
    case TxnCategory.subscription:
      return 'sub';
    case TxnCategory.magpiePay:
      return 'receipt';
  }
}

String maskedCard(String brand, String lastFour) =>
    '$brand \u2022\u2022\u2022\u2022 $lastFour';

String formatMoney(double value, String currency) {
  if (currency != 'INR') return formatCurrency(value);
  final parts = value.abs().toStringAsFixed(2).split('.');
  final intPart = parts[0];
  String grouped;
  if (intPart.length <= 3) {
    grouped = intPart;
  } else {
    final last3 = intPart.substring(intPart.length - 3);
    var rest = intPart.substring(0, intPart.length - 3);
    final chunks = <String>[];
    while (rest.length > 2) {
      chunks.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) chunks.insert(0, rest);
    grouped = '${chunks.join(',')},$last3';
  }
  return '\u20B9$grouped.${parts[1]}';
}

const Object _keep = Object();

class Txn {
  final String id;
  final String iconKey;
  final String title;
  final String subtitle;
  final double amount;
  final ExpenseType type;
  final TxnCategory category;
  final String cardLabel;
  final String currency;
  final String note;
  final String? logoKey;

  const Txn({
    required this.id,
    required this.iconKey,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.type,
    required this.category,
    required this.cardLabel,
    this.currency = 'USD',
    this.note = '',
    this.logoKey,
  });

  Txn copyWith({
    String? iconKey,
    String? title,
    String? subtitle,
    double? amount,
    ExpenseType? type,
    TxnCategory? category,
    String? cardLabel,
    String? currency,
    String? note,
    Object? logoKey = _keep,
  }) {
    return Txn(
      id: id,
      iconKey: iconKey ?? this.iconKey,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      cardLabel: cardLabel ?? this.cardLabel,
      currency: currency ?? this.currency,
      note: note ?? this.note,
      logoKey: identical(logoKey, _keep) ? this.logoKey : logoKey as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'iconKey': iconKey,
        'title': title,
        'subtitle': subtitle,
        'amount': amount,
        'type': type.name,
        'category': category.name,
        'cardLabel': cardLabel,
        'currency': currency,
        'note': note,
        if (logoKey != null) 'logoKey': logoKey,
      };

  factory Txn.fromJson(Map<String, dynamic> json) => Txn(
        id: json['id'] as String,
        iconKey: json['iconKey'] as String? ?? 'receipt',
        title: json['title'] as String? ?? '',
        subtitle: json['subtitle'] as String? ?? '',
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
        type: ExpenseType.values.firstWhere(
          (e) => e.name == json['type'],
          orElse: () => ExpenseType.expense,
        ),
        category: TxnCategory.values.firstWhere(
          (e) => e.name == json['category'],
          orElse: () => TxnCategory.bill,
        ),
        cardLabel: json['cardLabel'] as String? ?? '',
        currency: json['currency'] as String? ?? 'USD',
        note: json['note'] as String? ?? '',
        logoKey: json['logoKey'] as String?,
      );

  ExpenseItem toExpense() => ExpenseItem(
        id: id,
        iconKey: iconKey,
        title: title,
        subtitle: subtitle,
        amount: amount,
        type: type,
        logoKey: logoKey,
      );
}

const String _v9312 = 'VISA \u2022\u2022\u2022\u2022 9312';
const String _m2585 = 'MASTERCARD \u2022\u2022\u2022\u2022 2585';
const String _v7845 = 'VISA \u2022\u2022\u2022\u2022 7845';

const List<Txn> kSampleTxns = [
  Txn(id: 'grocery_grocery_store', iconKey: 'grocery', title: 'Grocery Store', subtitle: 'Nov 29 \u00b7 10:14 AM', amount: 84.50, type: ExpenseType.expense, category: TxnCategory.bill, cardLabel: _v9312),
  Txn(id: 'food_the_pasta_club', iconKey: 'food', title: 'The Pasta Club', subtitle: 'Nov 28 \u00b7 8:32 PM', amount: 36.00, type: ExpenseType.expense, category: TxnCategory.bill, cardLabel: _m2585),
  Txn(id: 'transport_uber_ride', iconKey: 'transport', title: 'Uber Ride', subtitle: 'Nov 28 \u00b7 6:15 PM', amount: 14.20, type: ExpenseType.expense, category: TxnCategory.bill, cardLabel: _v9312),
  Txn(id: 'income_salary_credit', iconKey: 'income', title: 'Salary Credit', subtitle: 'Nov 27 \u00b7 9:00 AM', amount: 5200.00, type: ExpenseType.income, category: TxnCategory.income, cardLabel: _v9312),
  Txn(id: 'media_netflix__monthly', iconKey: 'media', title: 'Netflix \u00b7 Monthly', subtitle: 'Nov 26 \u00b7 12:00 AM', amount: 15.99, type: ExpenseType.expense, category: TxnCategory.bill, cardLabel: _v7845),
  Txn(id: 'in_nifty_profit', iconKey: 'stock', title: 'NIFTY 50 Options Profit', subtitle: 'Nov 25 \u00b7 3:25 PM', amount: 18450.00, type: ExpenseType.income, category: TxnCategory.stock, cardLabel: _v9312, currency: 'INR', note: 'NIFTY 24500 CE'),
  Txn(id: 'in_banknifty_loss', iconKey: 'stock', title: 'BANKNIFTY Options Loss', subtitle: 'Nov 25 \u00b7 1:10 PM', amount: 7200.00, type: ExpenseType.expense, category: TxnCategory.stock, cardLabel: _v9312, currency: 'INR', note: 'BANKNIFTY 52000 PE'),
  Txn(id: 'in_reliance_buy', iconKey: 'stock', title: 'Reliance Shares Bought', subtitle: 'Nov 24 \u00b7 10:05 AM', amount: 29400.00, type: ExpenseType.expense, category: TxnCategory.stock, cardLabel: _v7845, currency: 'INR', note: '10 shares'),
  Txn(id: 'in_hdfc_sell', iconKey: 'stock', title: 'HDFC Bank Sold', subtitle: 'Nov 23 \u00b7 2:40 PM', amount: 16850.00, type: ExpenseType.income, category: TxnCategory.stock, cardLabel: _v7845, currency: 'INR'),
  Txn(id: 'in_zerodha_fund', iconKey: 'broker', title: 'Zerodha Fund Added', subtitle: 'Nov 22 \u00b7 9:00 AM', amount: 25000.00, type: ExpenseType.expense, category: TxnCategory.stock, cardLabel: _m2585, currency: 'INR', note: 'UPI'),
  Txn(id: 'in_zerodha_brokerage', iconKey: 'fee', title: 'Zerodha Brokerage', subtitle: 'Nov 22 \u00b7 11:59 PM', amount: 240.00, type: ExpenseType.expense, category: TxnCategory.stock, cardLabel: _m2585, currency: 'INR'),
  Txn(id: 'in_stt_charges', iconKey: 'fee', title: 'STT & Exchange Charges', subtitle: 'Nov 22 \u00b7 11:59 PM', amount: 186.40, type: ExpenseType.expense, category: TxnCategory.stock, cardLabel: _m2585, currency: 'INR'),
  Txn(id: 'in_gst_brokerage', iconKey: 'fee', title: 'GST on Brokerage', subtitle: 'Nov 22 \u00b7 11:59 PM', amount: 43.20, type: ExpenseType.expense, category: TxnCategory.stock, cardLabel: _m2585, currency: 'INR'),
  Txn(id: 'in_tcs_dividend', iconKey: 'stock', title: 'TCS Dividend', subtitle: 'Nov 21 \u00b7 10:00 AM', amount: 1200.00, type: ExpenseType.income, category: TxnCategory.stock, cardLabel: _v9312, currency: 'INR'),
  Txn(id: 'fx_eurusd_profit', iconKey: 'forex', title: 'EUR/USD Trade Profit', subtitle: 'Nov 20 \u00b7 5:45 PM', amount: 320.00, type: ExpenseType.income, category: TxnCategory.forex, cardLabel: _v9312, note: 'London session'),
  Txn(id: 'fx_gbpjpy_loss', iconKey: 'forex', title: 'GBP/JPY Trade Loss', subtitle: 'Nov 20 \u00b7 2:10 PM', amount: 145.00, type: ExpenseType.expense, category: TxnCategory.forex, cardLabel: _v9312),
  Txn(id: 'fx_usdinr_profit', iconKey: 'forex', title: 'USD/INR Trade Profit', subtitle: 'Nov 19 \u00b7 11:30 AM', amount: 96.50, type: ExpenseType.income, category: TxnCategory.forex, cardLabel: _v7845),
  Txn(id: 'fx_gold_profit', iconKey: 'gold', title: 'Gold XAU/USD Profit', subtitle: 'Nov 18 \u00b7 8:20 PM', amount: 410.00, type: ExpenseType.income, category: TxnCategory.forex, cardLabel: _v9312, note: 'NY session'),
  Txn(id: 'fx_broker_deposit', iconKey: 'broker', title: 'Broker Deposit', subtitle: 'Nov 17 \u00b7 9:30 AM', amount: 500.00, type: ExpenseType.expense, category: TxnCategory.forex, cardLabel: _m2585),
  Txn(id: 'fx_broker_withdraw', iconKey: 'broker', title: 'Broker Withdrawal', subtitle: 'Nov 16 \u00b7 4:00 PM', amount: 1200.00, type: ExpenseType.income, category: TxnCategory.forex, cardLabel: _v9312),
  Txn(id: 'fx_swap_charges', iconKey: 'fee', title: 'Swap / Overnight Charges', subtitle: 'Nov 15 \u00b7 12:00 AM', amount: 7.80, type: ExpenseType.expense, category: TxnCategory.forex, cardLabel: _v9312),
  Txn(id: 'fx_prop_fee', iconKey: 'fee', title: 'Prop Firm Challenge Fee', subtitle: 'Nov 14 \u00b7 3:00 PM', amount: 155.00, type: ExpenseType.expense, category: TxnCategory.forex, cardLabel: _v7845),
  Txn(id: 'fx_prop_payout', iconKey: 'forex', title: 'Prop Firm Payout', subtitle: 'Nov 13 \u00b7 6:00 PM', amount: 840.00, type: ExpenseType.income, category: TxnCategory.forex, cardLabel: _v9312),
  Txn(id: 'bill_tradingview', iconKey: 'sub', title: 'TradingView Subscription', subtitle: 'Nov 12 \u00b7 12:00 AM', amount: 14.95, type: ExpenseType.expense, category: TxnCategory.bill, cardLabel: _m2585),
  Txn(id: 'bill_vps', iconKey: 'server', title: 'Forex VPS Rent', subtitle: 'Nov 11 \u00b7 12:00 AM', amount: 18.00, type: ExpenseType.expense, category: TxnCategory.bill, cardLabel: _m2585),
  Txn(id: 'bill_course', iconKey: 'course', title: 'Trading Course', subtitle: 'Nov 10 \u00b7 7:20 PM', amount: 99.00, type: ExpenseType.expense, category: TxnCategory.bill, cardLabel: _v7845),
  Txn(id: 'bill_internet', iconKey: 'wifi', title: 'Internet Bill', subtitle: 'Nov 9 \u00b7 10:00 AM', amount: 999.00, type: ExpenseType.expense, category: TxnCategory.bill, cardLabel: _v9312, currency: 'INR'),
  Txn(id: 'crypto_usdt_in', iconKey: 'crypto', title: 'USDT Received', subtitle: 'Nov 8 \u00b7 1:30 PM', amount: 500.00, type: ExpenseType.income, category: TxnCategory.crypto, cardLabel: _v7845),
  Txn(id: 'crypto_btc_buy', iconKey: 'crypto', title: 'Bought BTC', subtitle: 'Nov 7 \u00b7 9:10 PM', amount: 750.00, type: ExpenseType.expense, category: TxnCategory.crypto, cardLabel: _v9312),
];

const List<Txn> kExtraSampleTxns = [
  Txn(id: 'x_usdt_in', iconKey: 'usdt', title: 'USDT Received', subtitle: 'Dec 1 \u00b7 8:40 AM', amount: 1250.00, type: ExpenseType.income, category: TxnCategory.crypto, cardLabel: _v9312, note: 'TRC20 \u00b7 P2P payment'),
  Txn(id: 'x_reliance_buy', iconKey: 'stock', title: 'Reliance Shares Bought', subtitle: 'Dec 1 \u00b7 8:15 AM', amount: 14820.00, type: ExpenseType.expense, category: TxnCategory.stock, cardLabel: _v7845, currency: 'INR', note: '5 shares'),
  Txn(id: 'x_binance_p2p', iconKey: 'usdt', title: 'Binance P2P USDT Sold', subtitle: 'Nov 30 \u00b7 8:30 PM', amount: 41500.00, type: ExpenseType.income, category: TxnCategory.crypto, cardLabel: _v9312, currency: 'INR', note: 'USDT \u2192 INR'),
  Txn(id: 'x_usdt_out', iconKey: 'usdt', title: 'USDT Payment Sent', subtitle: 'Nov 30 \u00b7 7:10 PM', amount: 300.00, type: ExpenseType.expense, category: TxnCategory.crypto, cardLabel: _m2585, note: 'TRC20 \u00b7 supplier payment'),
  Txn(id: 'x_eth_buy', iconKey: 'crypto', title: 'ETH Bought', subtitle: 'Nov 30 \u00b7 5:45 PM', amount: 420.00, type: ExpenseType.expense, category: TxnCategory.crypto, cardLabel: _v9312),
  Txn(id: 'x_nifty_put_profit', iconKey: 'option', title: 'NIFTY PUT Profit', subtitle: 'Nov 30 \u00b7 3:20 PM', amount: 9600.00, type: ExpenseType.income, category: TxnCategory.fno, cardLabel: _v9312, currency: 'INR', note: 'NIFTY 24400 PE'),
  Txn(id: 'x_banknifty_call', iconKey: 'option', title: 'BANKNIFTY CALL Bought', subtitle: 'Nov 30 \u00b7 2:05 PM', amount: 6500.00, type: ExpenseType.expense, category: TxnCategory.fno, cardLabel: _v7845, currency: 'INR', note: 'BANKNIFTY 52500 CE'),
  Txn(id: 'x_tata_motors', iconKey: 'stock', title: 'Tata Motors Bought', subtitle: 'Nov 30 \u00b7 12:30 PM', amount: 9250.00, type: ExpenseType.expense, category: TxnCategory.stock, cardLabel: _v7845, currency: 'INR', note: '10 shares'),
  Txn(id: 'x_infosys_sell', iconKey: 'stock', title: 'Infosys Shares Sold', subtitle: 'Nov 30 \u00b7 11:10 AM', amount: 22300.00, type: ExpenseType.income, category: TxnCategory.stock, cardLabel: _v9312, currency: 'INR'),
  Txn(id: 'x_tcs_buy', iconKey: 'stock', title: 'TCS Shares Bought', subtitle: 'Nov 30 \u00b7 10:25 AM', amount: 12450.00, type: ExpenseType.expense, category: TxnCategory.stock, cardLabel: _v9312, currency: 'INR', note: '3 shares'),
  Txn(id: 'x_tatasteel_div', iconKey: 'dividend', title: 'Tata Steel Dividend', subtitle: 'Nov 30 \u00b7 9:40 AM', amount: 780.00, type: ExpenseType.income, category: TxnCategory.stock, cardLabel: _v7845, currency: 'INR'),
  Txn(id: 'x_sol_profit', iconKey: 'crypto', title: 'SOL Trade Profit', subtitle: 'Nov 29 \u00b7 8:00 PM', amount: 185.00, type: ExpenseType.income, category: TxnCategory.crypto, cardLabel: _v9312),
  Txn(id: 'x_nifty_put_loss', iconKey: 'option', title: 'NIFTY PUT Loss', subtitle: 'Nov 29 \u00b7 6:40 PM', amount: 3200.00, type: ExpenseType.expense, category: TxnCategory.fno, cardLabel: _m2585, currency: 'INR', note: 'NIFTY 24300 PE'),
  Txn(id: 'x_sbi_sip', iconKey: 'fund', title: 'SBI Mutual Fund SIP', subtitle: 'Nov 29 \u00b7 4:00 PM', amount: 5000.00, type: ExpenseType.expense, category: TxnCategory.mutualFund, cardLabel: _v9312, currency: 'INR', note: 'Monthly SIP'),
  Txn(id: 'x_gold_etf', iconKey: 'gold', title: 'Gold ETF Bought', subtitle: 'Nov 29 \u00b7 1:15 PM', amount: 7500.00, type: ExpenseType.expense, category: TxnCategory.etf, cardLabel: _v7845, currency: 'INR'),
  Txn(id: 'x_hdfc_div', iconKey: 'dividend', title: 'HDFC Bank Dividend', subtitle: 'Nov 29 \u00b7 11:00 AM', amount: 2100.00, type: ExpenseType.income, category: TxnCategory.stock, cardLabel: _v9312, currency: 'INR'),
];
