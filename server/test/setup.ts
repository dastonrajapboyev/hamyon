// Har bir test faylidan oldin: bazaga migratsiyalarni qo'llash.
// `applyD1Migrations` allaqachon qo'llanganlarini qayta bajarmaydi.
import { applyD1Migrations } from 'cloudflare:test';
import { env } from 'cloudflare:workers';

await applyD1Migrations(env.DB, env.TEST_MIGRATIONS);
