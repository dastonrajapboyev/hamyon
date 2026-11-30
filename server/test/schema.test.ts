// =============================================================================
// schema.test.ts - BAZA CHEKLOVLARI (constraints) HAQIQATAN ISHLAYDIMI
// =============================================================================
// Flutter tomondagi drift_repositories_test.dart bilan bir xil g'oya:
// mock emas, haqiqiy SQLite (D1) va haqiqiy SQL cheklovlari.
// =============================================================================

import { env } from 'cloudflare:workers';
import { beforeEach, describe, expect, it } from 'vitest';
import { createDb } from '../src/db/client';
import { categories, transactions, users } from '../src/db/schema';

const db = createDb(env.DB);
const now = Date.UTC(2026, 10, 29, 12);

const category = (userId: string, id = 'default-food') => ({
  userId,
  id,
  name: 'Oziq-ovqat',
  type: 'expense' as const,
  iconKey: 'cart',
  colorArgb: 0xffff9500,
  createdAt: now,
  updatedAt: now,
});

const transaction = (userId: string, overrides = {}) => ({
  userId,
  id: '0193a1b2-0000-7000-8000-000000000001',
  type: 'expense' as const,
  amount: 24_500_000,
  categoryId: 'default-food',
  occurredAt: now,
  createdAt: now,
  updatedAt: now,
  ...overrides,
});

beforeEach(async () => {
  // D1'da foreign key'lar default holatda YOQIQ (Flutter'dagi SQLite'dan
  // farqli: u yerda PRAGMA bilan yoqardik). Har bir test toza boshlansin.
  await db.delete(transactions);
  await db.delete(categories);
  await db.delete(users);
  await db.insert(users).values([
    { id: 'user-a', createdAt: now },
    { id: 'user-b', createdAt: now },
  ]);
});

describe('categories', () => {
  it("bir xil default ID turli foydalanuvchilarda bo'la oladi", async () => {
    await db.insert(categories).values([category('user-a'), category('user-b')]);

    const rows = await db.select().from(categories);
    expect(rows).toHaveLength(2);
  });

  it("bitta foydalanuvchida takroriy ID bo'lmaydi", async () => {
    await db.insert(categories).values(category('user-a'));
    await expect(db.insert(categories).values(category('user-a'))).rejects.toThrow();
  });
});

describe('transactions', () => {
  beforeEach(async () => {
    await db.insert(categories).values([category('user-a'), category('user-b')]);
  });

  it('to\'g\'ri operatsiya saqlanadi', async () => {
    await db.insert(transactions).values(transaction('user-a'));
    const rows = await db.select().from(transactions);
    expect(rows[0]?.amount).toBe(24_500_000);
  });

  it("summa 0 bo'lsa rad etiladi (CHECK)", async () => {
    await expect(
      db.insert(transactions).values(transaction('user-a', { amount: 0 })),
    ).rejects.toThrow();
  });

  it("mavjud bo'lmagan kategoriyaga yozib bo'lmaydi (FOREIGN KEY)", async () => {
    await expect(
      db
        .insert(transactions)
        .values(transaction('user-a', { categoryId: 'yoq' })),
    ).rejects.toThrow();
  });

  it('boshqa foydalanuvchining kategoriyasiga bog\'lab bo\'lmaydi', async () => {
    // user-c'da kategoriya yo'q: user-a'nikini ishlatishga urinadi.
    await db.insert(users).values({ id: 'user-c', createdAt: now });
    await expect(
      db.insert(transactions).values(transaction('user-c')),
    ).rejects.toThrow();
  });

  it("bir xil ID turli foydalanuvchilarda bir-birini ustidan yozmaydi", async () => {
    await db.insert(transactions).values(transaction('user-a'));
    await db
      .insert(transactions)
      .values(transaction('user-b', { amount: 1 }))
      .onConflictDoUpdate({
        target: [transactions.userId, transactions.id],
        set: { amount: 1 },
      });

    const rows = await db.select().from(transactions);
    const a = rows.find((r) => r.userId === 'user-a');
    expect(a?.amount).toBe(24_500_000);
    expect(rows).toHaveLength(2);
  });
});
