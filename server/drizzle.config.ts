// drizzle-kit konfiguratsiyasi: `pnpm db:generate` sxemadan SQL migratsiya
// fayllarini `drizzle/` papkasiga yozadi. Flutter'dagi
// `dart run drift_dev schema dump` ning vazifasiga o'xshaydi, lekin bu yerda
// migratsiyaning o'zi (SQL) generatsiya qilinadi.
import { defineConfig } from 'drizzle-kit';

export default defineConfig({
  dialect: 'sqlite',
  schema: './src/db/schema.ts',
  out: './drizzle',
});
