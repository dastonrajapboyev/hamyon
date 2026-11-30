// Hono ilovasining "konteksti": `c.env` (Cloudflare binding'lari) va
// `c.var` (middleware'lar qo'yadigan qiymatlar) tiplari.
// Flutter'dagi Riverpod provider'lariga o'xshaydi: kerakli joyda
// `c.get('db')` deb olinadi, qayerda yaratilgani muhim emas.
import type { Db } from './db/client';

export type AppEnv = {
  // `Env` - `wrangler types` generatsiya qilgan interfeys
  // (worker-configuration.d.ts): DB, ALLOWED_ORIGINS...
  Bindings: Env;
  Variables: {
    db: Db;
  };
};
