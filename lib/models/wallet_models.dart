import 'package:flutter/material.dart';
import '../core/app_colors.dart';

enum CardBrand {
  visa,
  mastercard,
  amex,
  rupay,
  discover,
  jcb,
  diners,
  unionpay,
  unknown,
}

class CardBrandSpec {
  final CardBrand brand;
  final String label;
  final int cardLength;
  final int cvvLength;
  final List<int> groups;

  const CardBrandSpec({
    required this.brand,
    required this.label,
    required this.cardLength,
    required this.cvvLength,
    required this.groups,
  });

  String get cvvHint => '0' * cvvLength;

  String get numberHint => groups.map((g) => '0' * g).join(' ');
}

const Map<CardBrand, CardBrandSpec> kBrandSpecs = {
  CardBrand.visa: CardBrandSpec(
    brand: CardBrand.visa,
    label: 'VISA',
    cardLength: 16,
    cvvLength: 3,
    groups: [4, 4, 4, 4],
  ),
  CardBrand.mastercard: CardBrandSpec(
    brand: CardBrand.mastercard,
    label: 'MASTERCARD',
    cardLength: 16,
    cvvLength: 3,
    groups: [4, 4, 4, 4],
  ),
  CardBrand.amex: CardBrandSpec(
    brand: CardBrand.amex,
    label: 'AMEX',
    cardLength: 15,
    cvvLength: 4,
    groups: [4, 6, 5],
  ),
  CardBrand.rupay: CardBrandSpec(
    brand: CardBrand.rupay,
    label: 'RUPAY',
    cardLength: 16,
    cvvLength: 3,
    groups: [4, 4, 4, 4],
  ),
  CardBrand.discover: CardBrandSpec(
    brand: CardBrand.discover,
    label: 'DISCOVER',
    cardLength: 16,
    cvvLength: 3,
    groups: [4, 4, 4, 4],
  ),
  CardBrand.unknown: CardBrandSpec(
    brand: CardBrand.unknown,
    label: 'CARD',
    cardLength: 19,
    cvvLength: 3,
    groups: [4, 4, 4, 4, 3],
  ),
};

CardBrand detectCardBrand(String input) {
  final digits = input.replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) return CardBrand.unknown;

  // Visa: starts with 4
  if (digits.startsWith('4')) {
    return CardBrand.visa;
  }

  // Amex: starts with 34 or 37
  if (digits.startsWith('34') || digits.startsWith('37')) {
    return CardBrand.amex;
  }

  // Discover: starts with 6011 or 644-649 (must precede RuPay 60 check)
  if (digits.startsWith('6011')) {
    return CardBrand.discover;
  }
  if (digits.length >= 3) {
    final p3 = int.tryParse(digits.substring(0, 3)) ?? -1;
    if (p3 >= 644 && p3 <= 649) {
      return CardBrand.discover;
    }
  }

  // RuPay: starts with 60, 65, 81, 82, 508
  if (digits.startsWith('508') ||
      digits.startsWith('60') ||
      digits.startsWith('65') ||
      digits.startsWith('81') ||
      digits.startsWith('82')) {
    return CardBrand.rupay;
  }

  // Mastercard: starts with 51-55 or 2221-2720
  if (digits.length >= 2) {
    final p2 = int.tryParse(digits.substring(0, 2)) ?? -1;
    if (p2 >= 51 && p2 <= 55) {
      return CardBrand.mastercard;
    }
  }
  if (digits.length >= 4) {
    final p4 = int.tryParse(digits.substring(0, 4)) ?? -1;
    if (p4 >= 2221 && p4 <= 2720) {
      return CardBrand.mastercard;
    }
  }

  return CardBrand.unknown;
}

CardBrandSpec specForBrandName(String brandName) {
  final upper = brandName.toUpperCase();
  for (final entry in kBrandSpecs.entries) {
    if (entry.value.label == upper) return entry.value;
  }
  return kBrandSpecs[CardBrand.unknown]!;
}

bool isValidExpiry(String mmYy) {
  final match = RegExp(r'^(\d{2})/(\d{2})$').firstMatch(mmYy.trim());
  if (match == null) return false;
  final month = int.tryParse(match.group(1)!) ?? 0;
  final year = 2000 + (int.tryParse(match.group(2)!) ?? 0);
  if (month < 1 || month > 12) return false;
  final now = DateTime.now();
  if (year > now.year) return true;
  if (year == now.year && month >= now.month) return true;
  return false;
}

String formatCurrency(double value) {
  final isNeg = value < 0;
  final absVal = value.abs();
  final fixed = absVal.toStringAsFixed(2);
  final parts = fixed.split('.');
  final intPart = parts[0];
  final decPart = parts[1];
  final buffer = StringBuffer();
  for (int i = 0; i < intPart.length; i++) {
    final fromRight = intPart.length - i;
    if (i > 0 && fromRight % 3 == 0) buffer.write(',');
    buffer.write(intPart[i]);
  }
  return '${isNeg ? '-' : ''}\$${buffer.toString()}.$decPart';
}

String formatShortDateNow() {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final now = DateTime.now();
  final hour12 = now.hour % 12 == 0 ? 12 : now.hour % 12;
  final min = now.minute.toString().padLeft(2, '0');
  final ampm = now.hour >= 12 ? 'PM' : 'AM';
  return '${months[now.month - 1]} ${now.day} · $hour12:$min $ampm';
}

class WalletCard {
  final String id;
  final String brand;
  final String lastFour;
  final String holder;
  final double balance;
  final String expiry;
  final int colorIndex;
  final String? photoPath;

  const WalletCard({
    required this.id,
    required this.brand,
    required this.lastFour,
    required this.holder,
    required this.balance,
    required this.expiry,
    required this.colorIndex,
    this.photoPath,
  });

  List<Color> get gradient {
    final idx = colorIndex.clamp(0, AppColors.cardPalettes.length - 1);
    return AppColors.cardPalettes[idx];
  }

  WalletCard copyWith({
    String? id,
    String? brand,
    String? lastFour,
    String? holder,
    double? balance,
    String? expiry,
    int? colorIndex,
    String? photoPath,
    bool clearPhoto = false,
  }) {
    return WalletCard(
      id: id ?? this.id,
      brand: brand ?? this.brand,
      lastFour: lastFour ?? this.lastFour,
      holder: holder ?? this.holder,
      balance: balance ?? this.balance,
      expiry: expiry ?? this.expiry,
      colorIndex: colorIndex ?? this.colorIndex,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'brand': brand,
        'lastFour': lastFour,
        'holder': holder,
        'balance': balance,
        'expiry': expiry,
        'colorIndex': colorIndex,
        'photoPath': photoPath,
      };

  factory WalletCard.fromJson(Map<String, dynamic> json) => WalletCard(
        id: json['id'] as String,
        brand: json['brand'] as String,
        lastFour: json['lastFour'] as String,
        holder: json['holder'] as String,
        balance: (json['balance'] as num).toDouble(),
        expiry: json['expiry'] as String,
        colorIndex: (json['colorIndex'] as num?)?.toInt() ?? 0,
        photoPath: json['photoPath'] as String?,
      );
}

class WalletUser {
  final String id;
  final String name;
  final String? photoPath;

  const WalletUser({
    required this.id,
    required this.name,
    this.photoPath,
  });

  WalletUser copyWith({
    String? id,
    String? name,
    String? photoPath,
    bool clearPhoto = false,
  }) {
    return WalletUser(
      id: id ?? this.id,
      name: name ?? this.name,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'photoPath': photoPath,
      };

  factory WalletUser.fromJson(Map<String, dynamic> json) => WalletUser(
        id: json['id'] as String,
        name: json['name'] as String,
        photoPath: json['photoPath'] as String?,
      );
}

enum ExpenseType { expense, income, pendingRequest }

class ExpenseItem {
  final String id;
  final String iconKey;
  final String title;
  final String subtitle;
  final double amount;
  final ExpenseType type;
  final String? logoKey;

  const ExpenseItem({
    required this.id,
    required this.iconKey,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.type,
    this.logoKey,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'iconKey': iconKey,
        'title': title,
        'subtitle': subtitle,
        'amount': amount,
        'type': type.name,
        if (logoKey != null) 'logoKey': logoKey,
      };

  factory ExpenseItem.fromJson(Map<String, dynamic> json) => ExpenseItem(
        id: json['id'] as String,
        iconKey: json['iconKey'] as String? ?? 'receipt',
        title: json['title'] as String,
        subtitle: json['subtitle'] as String,
        amount: (json['amount'] as num).toDouble(),
        logoKey: json['logoKey'] as String?,
        type: ExpenseType.values.firstWhere(
          (e) => e.name == json['type'],
          orElse: () => ExpenseType.expense,
        ),
      );
}

class AppNotification {
  final String id;
  final String title;
  final String body;
  final String timeLabel;
  final bool isUnread;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timeLabel,
    this.isUnread = true,
  });

  AppNotification copyWith({bool? isUnread}) => AppNotification(
        id: id,
        title: title,
        body: body,
        timeLabel: timeLabel,
        isUnread: isUnread ?? this.isUnread,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'timeLabel': timeLabel,
        'isUnread': isUnread,
      };

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
        id: json['id'] as String,
        title: json['title'] as String,
        body: json['body'] as String,
        timeLabel: json['timeLabel'] as String,
        isUnread: json['isUnread'] as bool? ?? false,
      );
}

class UserProfile {
  final String name;
  final String tagline;
  final String? photoPath;

  const UserProfile({
    required this.name,
    required this.tagline,
    this.photoPath,
  });

  UserProfile copyWith({
    String? name,
    String? tagline,
    String? photoPath,
    bool clearPhoto = false,
  }) {
    return UserProfile(
      name: name ?? this.name,
      tagline: tagline ?? this.tagline,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'tagline': tagline,
        'photoPath': photoPath,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        name: json['name'] as String? ?? 'DailyFlutterUI',
        tagline: json['tagline'] as String? ?? "Let's save your money.",
        photoPath: json['photoPath'] as String?,
      );
}
