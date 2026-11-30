// =============================================================================
// schema.ts - D1 (SQLite) JADVALLARI
// =============================================================================
// Flutter'dagi Drift jadvallari bilan AYNAN bir xil tuzilma (5-dars):
//   lib/features/transactions/data/tables/categories_table.dart
//   lib/features/transactions/data/tables/transactions_table.dart
// Ikkala tomon ham SQLite, shuning uchun tiplar ham bir xil:
//   vaqt    -> INTEGER (UTC millisekund, JS'dagi Date.now())
//   pul     -> INTEGER (tiyin)
//   enum    -> TEXT ('income' | 'expense')
//
// Asosiy farq: serverda ko'p foydalanuvchi bor, shuning uchun har bir yozuv
// `user_id` ga bog'langan va kalitlar (PRIMARY KEY) `(user_id, id)` juftligi.
// =============================================================================

import { sql } from 'drizzle-orm';
import {
  check,
  foreignKey,
  index,
  integer,
  primaryKey,
  sqliteTable,
  text,
} from 'drizzle-orm/sqlite-core';

export const transactionTypes = ['income', 'expense'] as const;
export type TransactionType = (typeof transactionTypes)[number];

// Sync uchun har bir jadvalda bo'lishi shart bo'lgan maydonlar
// (Flutter'dagi `Syncable` interfeysi bilan bir xil, 4-dars).
const syncColumns = {
  createdAt: integer('created_at').notNull(),
  updatedAt: integer('updated_at').notNull(),
  deletedAt: integer('deleted_at'),
};

/**
 * Foydalanuvchilar. 10-darsda (auth) email, ism va boshqa ustunlar
 * qo'shiladi. Jadval hozirdan bor, chunki boshqa jadvallar unga bog'lanadi:
 * SQLite'da mavjud ustunga FOREIGN KEY'ni keyin qo'shib bo'lmaydi.
 */
export const users = sqliteTable('users', {
  id: text('id').primaryKey(),
  createdAt: integer('created_at').notNull(),
});

export const categories = sqliteTable(
  'categories',
  {
    userId: text('user_id')
      .notNull()
      .references(() => users.id, { onDelete: 'cascade' }),
    id: text('id').notNull(),
    name: text('name').notNull(),
    type: text('type', { enum: transactionTypes }).notNull(),
    iconKey: text('icon_key').notNull(),
    colorArgb: integer('color_argb').notNull(),
    sortOrder: integer('sort_order').notNull().default(0),
    ...syncColumns,
  },
  (t) => [
    // Nega `(user_id, id)`? Default kategoriyalarning ID'si hamma
    // foydalanuvchida bir xil ('default-food'): bu sync'da dublikat
    // bo'lmasligi uchun ataylab qilingan (5-dars). Shuning uchun `id`
    // yolg'iz o'zi unikal emas, faqat foydalanuvchi ichida unikal.
    primaryKey({ columns: [t.userId, t.id] }),
    // Sync: "shu foydalanuvchining X vaqtdan keyin o'zgargan yozuvlari".
    index('categories_user_updated').on(t.userId, t.updatedAt),
    check('categories_type_valid', sql`${t.type} in ('income', 'expense')`),
  ],
);

export const transactions = sqliteTable(
  'transactions',
  {
    userId: text('user_id')
      .notNull()
      .references(() => users.id, { onDelete: 'cascade' }),
    id: text('id').notNull(),
    type: text('type', { enum: transactionTypes }).notNull(),
    amount: integer('amount').notNull(),
    categoryId: text('category_id').notNull(),
    note: text('note'),
    occurredAt: integer('occurred_at').notNull(),
    ...syncColumns,
  },
  (t) => [
    // UUID v7 global unikal bo'lsa ham kalit `(user_id, id)`: aks holda
    // bir foydalanuvchi boshqasining ID'sini yuborib, uning yozuvini
    // "upsert" bilan ustidan yozib yuborishi mumkin edi.
    primaryKey({ columns: [t.userId, t.id] }),
    // Kategoriya shu foydalanuvchiniki bo'lishi shart (kompozit FK).
    foreignKey({
      name: 'transactions_category_fk',
      columns: [t.userId, t.categoryId],
      foreignColumns: [categories.userId, categories.id],
    }),
    index('transactions_user_updated').on(t.userId, t.updatedAt),
    index('transactions_user_occurred').on(t.userId, t.occurredAt),
    // Flutter'dagi kabi: baza ham noto'g'ri summani qabul qilmaydi.
    check('transactions_amount_positive', sql`${t.amount} > 0`),
    check('transactions_type_valid', sql`${t.type} in ('income', 'expense')`),
  ],
);
