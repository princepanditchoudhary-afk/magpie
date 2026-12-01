import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/wallet_models.dart';
import '../models/transaction_models.dart';

class WalletData {
  final List<WalletCard> cards;
  final List<WalletUser> users;
  final List<ExpenseItem> expenses;
  final List<AppNotification> notifications;
  final UserProfile profile;
  final bool hapticsEnabled;

  const WalletData({
    required this.cards,
    required this.users,
    required this.expenses,
    required this.notifications,
    required this.profile,
    required this.hapticsEnabled,
  });
}

class WalletStore {
  WalletStore._();

  static const _kCardsKey = 'vortx_cards_v1';
  static const _kUsersKey = 'vortx_users_v1';
  static const _kExpensesKey = 'vortx_expenses_v1';
  static const _kNotifsKey = 'vortx_notifs_v1';
  static const _kProfileKey = 'vortx_profile_v1';
  static const _kHapticsKey = 'vortx_haptics_v1';
  static const _kTxnsKey = 'vortx_txns_v1';

  static final ImagePicker _picker = ImagePicker();

  static WalletData defaultData() {
    return const WalletData(
      profile: UserProfile(
        name: 'DailyFlutterUI',
        tagline: "Let's save your money.",
      ),
      hapticsEnabled: true,
      cards: [
        WalletCard(
          id: 'c1',
          brand: 'VISA',
          lastFour: '9312',
          holder: 'dailyflutterui',
          balance: 12440.00,
          expiry: '03/27',
          colorIndex: 1,
        ),
        WalletCard(
          id: 'c2',
          brand: 'MASTERCARD',
          lastFour: '2585',
          holder: 'dailyflutterui',
          balance: 8350.50,
          expiry: '11/25',
          colorIndex: 2,
        ),
        WalletCard(
          id: 'c3',
          brand: 'VISA',
          lastFour: '7845',
          holder: 'dailyflutterui',
          balance: 56782.80,
          expiry: '08/26',
          colorIndex: 0,
        ),
      ],
      users: [
        WalletUser(id: 'u1', name: 'Alex Rivera'),
        WalletUser(id: 'u2', name: 'Maya Lin'),
        WalletUser(id: 'u3', name: 'Sam Patel'),
        WalletUser(id: 'u4', name: 'Elena Brooks'),
      ],
      expenses: [
        ExpenseItem(
          id: 'e1',
          iconKey: 'grocery',
          title: 'Grocery Store',
          subtitle: 'Nov 29 · 10:14 AM',
          amount: 84.50,
          type: ExpenseType.expense,
        ),
        ExpenseItem(
          id: 'e2',
          iconKey: 'food',
          title: 'The Pasta Club',
          subtitle: 'Nov 28 · 8:32 PM',
          amount: 36.00,
          type: ExpenseType.expense,
        ),
        ExpenseItem(
          id: 'e3',
          iconKey: 'taxi',
          title: 'Uber Ride',
          subtitle: 'Nov 28 · 6:15 PM',
          amount: 14.20,
          type: ExpenseType.expense,
        ),
        ExpenseItem(
          id: 'e4',
          iconKey: 'income',
          title: 'Salary Credit',
          subtitle: 'Nov 27 · 9:00 AM',
          amount: 5200.00,
          type: ExpenseType.income,
        ),
        ExpenseItem(
          id: 'e5',
          iconKey: 'media',
          title: 'Netflix · Monthly',
          subtitle: 'Nov 26 · 12:00 AM',
          amount: 15.99,
          type: ExpenseType.expense,
        ),
      ],
      notifications: [
        AppNotification(
          id: 'n1',
          title: 'Welcome to VORTX',
          body: 'Your demo wallet is ready. Swipe down on the front card to cycle cards.',
          timeLabel: 'Just now',
          isUnread: true,
        ),
        AppNotification(
          id: 'n2',
          title: 'Salary Credit Received',
          body: '+\$5,200.00 added to your account.',
          timeLabel: '2d ago',
          isUnread: false,
        ),
      ],
    );
  }

  static Future<WalletData> load() async {
    final prefs = await SharedPreferences.getInstance();
    final defaults = defaultData();

    List<WalletCard> cards = defaults.cards;
    final cardsRaw = prefs.getString(_kCardsKey);
    if (cardsRaw != null) {
      final list = jsonDecode(cardsRaw) as List<dynamic>;
      cards = list
          .map((e) => WalletCard.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    List<WalletUser> users = defaults.users;
    final usersRaw = prefs.getString(_kUsersKey);
    if (usersRaw != null) {
      final list = jsonDecode(usersRaw) as List<dynamic>;
      users = list
          .map((e) => WalletUser.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    List<ExpenseItem> expenses = defaults.expenses;
    final expensesRaw = prefs.getString(_kExpensesKey);
    if (expensesRaw != null) {
      final list = jsonDecode(expensesRaw) as List<dynamic>;
      expenses = list
          .map((e) => ExpenseItem.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    List<AppNotification> notifs = defaults.notifications;
    final notifsRaw = prefs.getString(_kNotifsKey);
    if (notifsRaw != null) {
      final list = jsonDecode(notifsRaw) as List<dynamic>;
      notifs = list
          .map((e) => AppNotification.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    UserProfile profile = defaults.profile;
    final profileRaw = prefs.getString(_kProfileKey);
    if (profileRaw != null) {
      profile = UserProfile.fromJson(
        jsonDecode(profileRaw) as Map<String, dynamic>,
      );
    }

    final hapticsEnabled = prefs.getBool(_kHapticsKey) ?? true;

    return WalletData(
      cards: cards,
      users: users,
      expenses: expenses,
      notifications: notifs,
      profile: profile,
      hapticsEnabled: hapticsEnabled,
    );
  }

  static Future<void> saveCards(List<WalletCard> cards) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kCardsKey,
      jsonEncode(cards.map((e) => e.toJson()).toList()),
    );
  }

  static Future<void> saveUsers(List<WalletUser> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kUsersKey,
      jsonEncode(users.map((e) => e.toJson()).toList()),
    );
  }

  static Future<void> saveExpenses(List<ExpenseItem> expenses) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kExpensesKey,
      jsonEncode(expenses.map((e) => e.toJson()).toList()),
    );
  }

  static Future<void> saveNotifications(List<AppNotification> notifs) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kNotifsKey,
      jsonEncode(notifs.map((e) => e.toJson()).toList()),
    );
  }

  static Future<void> saveProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kProfileKey, jsonEncode(profile.toJson()));
  }

  static Future<void> saveHaptics(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kHapticsKey, enabled);
  }

  static Future<List<WalletCard>?> loadSavedCards() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kCardsKey);
    if (raw == null) return null;
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => WalletCard.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static const String _kSeedV2 = 'vortx_txns_seed_v2';

  static Future<List<Txn>?> loadSavedTxns() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kTxnsKey);
    final seeded = prefs.getBool(_kSeedV2) ?? false;
    if (raw == null && seeded) return null;
    final list = raw == null
        ? List<Txn>.of(kSampleTxns)
        : (jsonDecode(raw) as List<dynamic>)
            .map((e) => Txn.fromJson(e as Map<String, dynamic>))
            .toList();
    if (!seeded) {
      final have = list.map((t) => t.id).toSet();
      final extras =
          kExtraSampleTxns.where((t) => !have.contains(t.id)).toList();
      var at = list.indexWhere((t) => !t.id.startsWith('txn_'));
      if (at < 0) at = list.length;
      list.insertAll(at, extras);
      await prefs.setBool(_kSeedV2, true);
      await prefs.setString(
        _kTxnsKey,
        jsonEncode(list.map((e) => e.toJson()).toList()),
      );
    }
    return list;
  }

  static Future<void> saveTxns(List<Txn> txns) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kTxnsKey,
      jsonEncode(txns.map((e) => e.toJson()).toList()),
    );
  }

  static Future<WalletData> resetDemoData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kCardsKey);
    await prefs.remove(_kUsersKey);
    await prefs.remove(_kExpensesKey);
    await prefs.remove(_kNotifsKey);
    await prefs.remove(_kProfileKey);
    await prefs.remove(_kHapticsKey);
    await prefs.remove(_kTxnsKey);
    await prefs.remove(_kSeedV2);

    try {
      final docDir = await getApplicationDocumentsDirectory();
      final mediaDir = Directory('${docDir.path}/vortx_media');
      if (await mediaDir.exists()) {
        await mediaDir.delete(recursive: true);
      }
    } catch (_) {}

    return defaultData();
  }

  static Future<String?> pickAndPersistImage(
    ImageSource source,
    String prefix,
  ) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1200,
        imageQuality: 85,
      );
      if (picked == null) return null;
      final docDir = await getApplicationDocumentsDirectory();
      final mediaDir = Directory('${docDir.path}/vortx_media');
      if (!await mediaDir.exists()) {
        await mediaDir.create(recursive: true);
      }
      final destPath =
          '${mediaDir.path}/${prefix}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final bytes = await picked.readAsBytes();
      await File(destPath).writeAsBytes(bytes, flush: true);
      return destPath;
    } catch (_) {
      return null;
    }
  }

  static Future<void> deleteLocalImage(String? path) async {
    if (path == null || path.isEmpty) return;
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }
}
