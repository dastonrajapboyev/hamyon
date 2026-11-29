import 'package:flutter_test/flutter_test.dart';
import 'package:hamyon/core/domain/money.dart';
import 'package:hamyon/features/home/presentation/models/day_group.dart';
import 'package:hamyon/features/transactions/domain/entities/category.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_type.dart';

void main() {
  final created = DateTime.utc(2026, 11, 29);

  final food = Category(
    id: 'food',
    name: 'Oziq-ovqat',
    type: TransactionType.expense,
    iconKey: 'cart',
    colorArgb: 0xFFFF9500,
    createdAt: created,
    updatedAt: created,
  );

  Transaction tx(
    String id,
    DateTime occurredAt, {
    TransactionType type = TransactionType.expense,
    int major = 1000,
    String categoryId = 'food',
  }) => Transaction.create(
    id: id,
    now: created,
    type: type,
    amount: Money.fromMajor(major),
    categoryId: categoryId,
    occurredAt: occurredAt,
  );

  test('bir kundagilar bitta guruhda, tartib saqlanadi', () {
    // Lokal vaqtlar (foydalanuvchi kuni).
    final groups = groupByDay(
      [
        tx('a', DateTime(2026, 11, 29, 20)),
        tx('b', DateTime(2026, 11, 29, 8)),
        tx('c', DateTime(2026, 11, 27, 12)),
      ],
      {'food': food},
    );

    expect(groups, hasLength(2));
    expect(groups[0].day, DateTime(2026, 11, 29));
    expect(groups[0].items.map((i) => i.transaction.id), ['a', 'b']);
    expect(groups[1].day, DateTime(2026, 11, 27));
    expect(groups[0].items.first.category, food);
  });

  test('kunlik jami: daromad minus xarajat', () {
    final groups = groupByDay(
      [
        tx(
          'a',
          DateTime(2026, 11, 29, 20),
          type: TransactionType.income,
          major: 5000,
        ),
        tx('b', DateTime(2026, 11, 29, 8), major: 1200),
      ],
      {'food': food},
    );

    expect(groups.single.total, const Money.fromMajor(3800));
  });

  test("kategoriya topilmasa - null (o'chirilgan kategoriya)", () {
    final groups = groupByDay(
      [tx('a', DateTime(2026, 11, 29), categoryId: 'yoq')],
      {'food': food},
    );

    expect(groups.single.items.single.category, isNull);
  });
}
