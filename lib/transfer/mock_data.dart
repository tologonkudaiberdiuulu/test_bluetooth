import 'dart:math';

import 'user_profile.dart';

const _names = [
  'Айбек Осмонов',
  'Нурлан Асанов',
  'Гульнара Иманова',
  'Азамат Беков',
  'Динара Сатыбалдиева',
  'Бакыт Джумабеков',
  'Чолпон Абдыева',
  'Эрлан Токтогулов',
];

const _currencies = ['KGS', 'USD', 'EUR', 'RUB'];

String _accountNumber(Random r) {
  // Compact 12-digit account number formatted in groups.
  final digits = List.generate(12, (_) => r.nextInt(10)).join();
  return '${digits.substring(0, 4)} ${digits.substring(4, 8)} ${digits.substring(8)}';
}

/// Builds a random mock profile so two devices show different users.
UserProfile generateMockProfile() {
  final r = Random();
  final id = (100000 + r.nextInt(900000)).toString();
  final name = _names[r.nextInt(_names.length)];
  final accountCount = 1 + r.nextInt(2); // 1 or 2 accounts
  final used = <String>{};
  final accounts = <Account>[];
  for (var i = 0; i < accountCount; i++) {
    String cur;
    do {
      cur = _currencies[r.nextInt(_currencies.length)];
    } while (!used.add(cur));
    accounts.add(Account(number: _accountNumber(r), currency: cur));
  }
  return UserProfile(id: id, username: name, accounts: accounts);
}

/// This device's profile (generated once per launch).
final UserProfile myProfile = generateMockProfile();
