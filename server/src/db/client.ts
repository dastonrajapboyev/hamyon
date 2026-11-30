// D1 ulanishidan type-safe Drizzle klienti.
// Flutter'dagi `AppDatabase` ga o'xshaydi, lekin serverda har bir so'rov
// uchun yangi (yengil) obyekt yaratiladi: Worker'da "global ulanish" yo'q,
// binding (`env.DB`) har bir so'rov bilan keladi.
import { drizzle } from 'drizzle-orm/d1';
import * as schema from './schema';

export const createDb = (d1: D1Database) => drizzle(d1, { schema });

export type Db = ReturnType<typeof createDb>;
