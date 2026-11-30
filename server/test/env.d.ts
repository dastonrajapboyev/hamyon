// Testlarga qo'shimcha binding: vitest.config.ts dagi `TEST_MIGRATIONS`.
// `Cloudflare.Env` - wrangler types generatsiya qilgan interfeys, uni
// kengaytiramiz (TS'dagi declaration merging).
declare namespace Cloudflare {
  interface Env {
    TEST_MIGRATIONS: import('cloudflare:test').D1Migration[];
  }
}
