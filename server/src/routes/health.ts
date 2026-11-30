// =============================================================================
// health.ts - "SERVER TIRIKMI?" ENDPOINT'I
// =============================================================================
// Monitoring va deploy tekshiruvi uchun: server javob beradimi VA baza
// ishlaydimi. Faqat "ok" qaytaradigan health check baza o'chib qolganini
// ko'rsatmaydi, shuning uchun `select 1` ham bajariladi.
// =============================================================================

import { OpenAPIHono, createRoute, z } from '@hono/zod-openapi';
import { sql } from 'drizzle-orm';
import type { AppEnv } from '../types';

// Javob sxemasi. Zod bir vaqtda 3 ish qiladi:
//   1) TypeScript tipi (`z.infer`),
//   2) runtime tekshiruv,
//   3) OpenAPI hujjati (/openapi.json, /docs).
// Flutter tomonda shu sxemadan Dart modeli generatsiya qilish mumkin (12-dars).
const HealthSchema = z
  .object({
    status: z.literal('ok'),
    database: z.literal('ok'),
    time: z.number().int().openapi({ example: 1764460800000 }),
  })
  .openapi('Health');

const route = createRoute({
  method: 'get',
  path: '/health',
  tags: ['System'],
  summary: 'Server va baza holati',
  responses: {
    200: {
      description: 'Server va baza ishlayapti',
      content: { 'application/json': { schema: HealthSchema } },
    },
  },
});

export const healthRoutes = new OpenAPIHono<AppEnv>().openapi(
  route,
  async (c) => {
    await c.get('db').run(sql`select 1`);
    // `c.json(..., 200)` - status sxemadagi bilan mos kelishi tekshiriladi.
    return c.json(
      { status: 'ok', database: 'ok', time: Date.now() } as const,
      200,
    );
  },
);
