# 09-dars: Backend - Hono + D1 + Drizzle

## 🎯 Maqsad
- `server/` papkasida Cloudflare Worker loyihasini sozlash (pnpm, TypeScript)
- Drizzle bilan D1 (SQLite) sxemasi: Flutter'dagi Drift jadvallarining "egizagi"
- Ko'p foydalanuvchili baza: kompozit kalitlar `(user_id, id)`
- SQL migratsiyalar (`drizzle-kit generate` → `wrangler d1 migrations apply`)
- Hono + Zod + OpenAPI: `/health`, `/openapi.json`, `/docs` (Swagger UI)
- Testlar haqiqiy Workers runtime'ida (`workerd`) lokal D1 bilan
- CI: server o'zgarganda typecheck + testlar

---

## 1. Fayllar

```
server/
├── package.json              # pnpm, skriptlar
├── pnpm-workspace.yaml       # allowBuilds: esbuild, workerd
├── wrangler.jsonc            # Worker konfiguratsiyasi, D1 binding, CORS manzillari
├── worker-configuration.d.ts # ⚙️ `wrangler types` generatsiyasi (Env tipi)
├── drizzle.config.ts
├── drizzle/0000_init.sql     # ⚙️ birinchi migratsiya
├── src/
│   ├── index.ts              # kirish nuqtasi (main.dart)
│   ├── app.ts                # Hono ilova: middleware, marshrutlar, xatolar
│   ├── types.ts              # AppEnv: c.env va c.var tiplari
│   ├── db/schema.ts          # jadvallar
│   ├── db/client.ts          # Drizzle klienti
│   └── routes/health.ts
├── test/                     # vitest + @cloudflare/vitest-plugin
└── vitest.config.ts
.github/workflows/server-ci.yml
```

## 2. Stek: nega aynan shu?

| Qatlam | Tanlov | Nega |
|---|---|---|
| Runtime | Cloudflare Workers | Server boshqarish yo'q, bepul tarif yetadi, butun dunyoda tez |
| Framework | Hono | Express'ga o'xshaydi, lekin Web standartlari (Request/Response) ustida, Workers uchun yaratilgan |
| Baza | D1 | SQLite, Flutter'dagi Drift ham SQLite: sxemalar deyarli bir xil |
| ORM | Drizzle | Type-safe, SQL'ga yaqin, Drift'ga o'xshash API |
| Validatsiya | Zod + `@hono/zod-openapi` | Bitta sxemadan: TS tipi + runtime tekshiruv + OpenAPI hujjat |
| Test | vitest + `@cloudflare/vitest-plugin` | Testlar Node'da emas, production'dagi `workerd`da |

## 3. Flutter ↔ Server: bir xil sxema

| | Flutter (Drift) | Server (Drizzle) |
|---|---|---|
| Jadval | `class Transactions extends Table` | `sqliteTable('transactions', {...})` |
| Vaqt | `integer().map(UtcDateTimeConverter())` | `integer('created_at')` (UTC ms) |
| Pul | `integer().map(MoneyConverter())` | `integer('amount')` (tiyin) |
| Enum | `textEnum<TransactionType>()` | `text('type', { enum: [...] })` |
| CHECK | `.check(amount.isBiggerThanValue(0))` | `check('...', sql\`amount > 0\`)` |
| Kalit | `id` | **`(user_id, id)`** |
| Migratsiya | `schemaVersion` + `onUpgrade` | `drizzle/0000_init.sql` |

### Nega `(user_id, id)`?
1. **Default kategoriyalar** hamma foydalanuvchida bir xil ID'ga ega (`default-food`,
   5-dars). Demak `id` yolg'iz o'zi unikal emas.
2. **Xavfsizlik:** transaksiya ID'si (UUID v7) global unikal bo'lsa ham, kalit
   faqat `id` bo'lsa, bir foydalanuvchi boshqasining ID'sini yuborib, uning
   yozuvini upsert bilan ustidan yozib yuborishi mumkin edi.
   `schema.test.ts` bu holatni tekshiradi.
3. **Kompozit foreign key** `(user_id, category_id) → categories(user_id, id)`:
   operatsiyani boshqa foydalanuvchining kategoriyasiga bog'lab bo'lmaydi.

`users` jadvali hozircha 2 ustunli. 10-darsda (auth) kengaytiriladi, lekin hozirdan
bor, chunki SQLite'da mavjud ustunga FOREIGN KEY'ni keyinroq qo'shib bo'lmaydi.

## 4. Migratsiyalar

```bash
pnpm db:generate           # schema.ts -> drizzle/NNNN_*.sql
pnpm db:migrate:local      # lokal D1'ga qo'llash (.wrangler/state)
```

Prisma'dagi `prisma migrate dev` ga o'xshaydi: sxema o'zgaradi → yangi SQL fayl
→ bazaga qo'llanadi. SQL fayllar **git'ga commit qilinadi**. Ular bazaning
tarixi, production'ga aynan shular qo'llanadi.

## 5. Hono ilovasi

```ts
const app = new OpenAPIHono<AppEnv>();
app.use(requestId());      // har bir so'rovga ID
app.use(logger());
app.use(secureHeaders());  // X-Content-Type-Options va boshqalar
app.use(cors(...));        // faqat ruxsat berilgan manzillar
app.use((c, next) => { c.set('db', createDb(c.env.DB)); return next(); });
app.route('/', healthRoutes);
```

| Express | Hono |
|---|---|
| `req, res` | `c` (context) |
| `res.json(x)` | `return c.json(x, 200)` |
| `process.env.X` | `c.env.X` (wrangler binding) |
| `res.locals.db` | `c.set('db', ...)` / `c.get('db')` |
| `app.use(errorHandler)` | `app.onError(...)`, `app.notFound(...)` |

**`c.env` - Riverpod'ga o'xshash g'oya:** resurslar (baza, sozlamalar)
global o'zgaruvchidan emas, kontekstdan olinadi. Testda boshqa baza berish oson.

### Bitta sxema - uch vazifa (Zod + OpenAPI)
```ts
const HealthSchema = z.object({ status: z.literal('ok'), ... }).openapi('Health');
```
1. TypeScript tipi; 2. runtime tekshiruv; 3. `/openapi.json` hujjat.
`/docs` - Swagger UI (brauzerda API'ni sinash). 12-darsda OpenAPI'dan Dart
klienti generatsiya qilish mumkinligini ko'ramiz.

### Xatolar formati
Hamma xato bir xil JSON: `{ "error": "not_found" }`. Ichki xato tafsilotlari
(stack trace) foydalanuvchiga ko'rsatilmaydi, faqat logga yoziladi.

## 6. Testlar: haqiqiy runtime

```ts
// vitest.config.ts
plugins: [cloudflareTest({ wrangler: { configPath: './wrangler.jsonc' }, ... })]

// test
import { env, exports } from 'cloudflare:workers';
const res = await exports.default.fetch(new Request('https://api.test/health'));
```

| Flutter | Server |
|---|---|
| `AppDatabase(NativeDatabase.memory())` | `cloudflareTest` - har test fayli izolyatsiyalangan D1 |
| `pumpHamyonApp(tester)` | `exports.default.fetch(request)` |
| `drift_repositories_test.dart` | `schema.test.ts` |

### Test haqiqatan biror narsani tekshiradimi?
Hamma testlar birinchi urinishdayoq o'tdi. Bu ham yaxshi, ham shubhali: test
hech narsani tekshirmayotgan bo'lishi ham mumkin. Tekshirish uchun migratsiyadan
`CHECK (amount > 0)` ni **vaqtincha olib tashladik**: aynan
`summa 0 bo'lsa rad etiladi` testi yiqildi. Demak test ishlaydi. Bu usul
**mutation testing** deyiladi.

## 7. Uchrab o'tgan holatlar ⚠️

| Holat | Saboq |
|---|---|
| `@cloudflare/vitest-pool-workers` **deprecated** | Yangi nomi `@cloudflare/vitest-plugin`. Yangi loyihani eskirgan paketdan boshlamaslik uchun README'ni o'qish kerak |
| `cloudflare:test`dagi `env`, `SELF` deprecated | Endi `import { env, exports } from 'cloudflare:workers'` |
| pnpm 12 install skriptlarini blokladi | Supply-chain himoyasi. Faqat kerakli paketlarga ruxsat: `pnpm approve-builds esbuild workerd` → `pnpm-workspace.yaml` |
| `wrangler dev` to'xtatilgandan keyin port band qoldi | Windows'da `node` → `workerd` jarayon daraxti to'liq yopilmaydi. Port egasini tekshirish: `Get-NetTCPConnection -LocalPort 8787` |
| `flutter analyze` 133 soniya | Dart analyzer `server/node_modules`ni aylanib chiqdi. `analysis_options.yaml`ga `server/**` → 7 soniya |

---

## ▶️ Ishga tushirish

```bash
cd server
pnpm install
pnpm db:migrate:local
pnpm dev                   # http://localhost:8787/health, /docs
pnpm test
pnpm typecheck
```

## 📝 Topshiriq

1. `GET /version` endpoint'ini qo'shing: `{ "version": "0.1.0", "commit": "..." }`.
   Zod sxemasi bilan, OpenAPI hujjatida ko'rinsin, test yozing.
   (Maslahat: `wrangler.jsonc`ning `vars` bo'limi.)
2. `categories` jadvaliga `CHECK (length(name) BETWEEN 1 AND 50)` qo'shing
   (Flutter'dagi `withLength(min: 1, max: 50)` bilan bir xil). `pnpm db:generate`
   ishga tushiring: yangi migratsiya qanday ko'rinadi? SQLite CHECK'ni qanday
   qo'shadi (jadvalni qayta yaratadi)? Test yozing.
3. `app.onError`ga Zod validatsiya xatolari uchun alohida javob qo'shing:
   `400 { "error": "validation_error", "issues": [...] }`.
4. ⭐ Savol: foydalanuvchi o'chirilganda (`users`dan) uning ma'lumotlari bilan
   nima bo'ladi? Sxemadagi `onDelete: 'cascade'`ga qarang. GDPR nuqtai nazaridan
   bu to'g'rimi? Sync uchun-chi (soft delete)?
