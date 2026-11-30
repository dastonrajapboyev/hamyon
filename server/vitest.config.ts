// =============================================================================
// vitest.config.ts - TESTLAR HAQIQIY WORKERS RUNTIME'IDA
// =============================================================================
// Testlar Node.js'da emas, Cloudflare'ning `workerd` runtime'ida (Miniflare)
// ishlaydi: production bilan bir xil API'lar va lokal D1 baza.
// Flutter'dagi `NativeDatabase.memory()` (5-dars) ga o'xshaydi: har bir test
// fayli o'z izolyatsiyalangan bazasini oladi.
// =============================================================================

import { cloudflareTest, readD1Migrations } from '@cloudflare/vitest-plugin';
import { defineConfig } from 'vitest/config';

export default defineConfig(async () => {
  // `drizzle/` dagi SQL migratsiyalarni Node.js tomonda o'qiymiz va test
  // worker'iga binding sifatida uzatamiz. `test/setup.ts` ularni qo'llaydi.
  const migrations = await readD1Migrations('./drizzle');

  return {
    plugins: [
      cloudflareTest({
        wrangler: { configPath: './wrangler.jsonc' },
        miniflare: {
          bindings: { TEST_MIGRATIONS: migrations },
        },
      }),
    ],
    test: {
      setupFiles: ['./test/setup.ts'],
    },
  };
});
