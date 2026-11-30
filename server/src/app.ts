// =============================================================================
// app.ts - HONO ILOVASI (marshrutlar va middleware'lar)
// =============================================================================
// Express'ga juda o'xshaydi, lekin Cloudflare Workers uchun yaratilgan:
// Node.js'siz, Web standartlari (Request/Response) ustida ishlaydi.
//
//   Express                      Hono
//   app.use(cors())              app.use(cors())
//   app.get('/x', (req, res))    app.get('/x', (c) => c.json(...))
//   req.params / res.json        c.req.param() / c.json()
// =============================================================================

import { swaggerUI } from '@hono/swagger-ui';
import { OpenAPIHono } from '@hono/zod-openapi';
import { cors } from 'hono/cors';
import { HTTPException } from 'hono/http-exception';
import { logger } from 'hono/logger';
import { requestId } from 'hono/request-id';
import { secureHeaders } from 'hono/secure-headers';
import { createDb } from './db/client';
import { healthRoutes } from './routes/health';
import type { AppEnv } from './types';

export const createApp = () => {
  const app = new OpenAPIHono<AppEnv>();

  // --- Middleware'lar (har bir so'rovda, yozilgan tartibda) ---------------
  app.use(requestId()); // har bir so'rovga ID: loglarda kuzatish uchun
  app.use(logger());
  app.use(secureHeaders()); // X-Content-Type-Options, X-Frame-Options...

  // CORS: faqat bizning web ilovamiz (localhost va GitHub Pages) brauzerdan
  // murojaat qila oladi. Telefon ilovasiga CORS ta'sir qilmaydi.
  app.use('*', async (c, next) => {
    const allowed = c.env.ALLOWED_ORIGINS.split(',').map((o) => o.trim());
    return cors({ origin: allowed, maxAge: 600 })(c, next);
  });

  // Har bir so'rov uchun Drizzle klienti. Route ichida `c.get('db')`.
  app.use(async (c, next) => {
    c.set('db', createDb(c.env.DB));
    await next();
  });

  // --- Marshrutlar -----------------------------------------------------------
  app.route('/', healthRoutes);

  // --- API hujjati -----------------------------------------------------------
  app.doc31('/openapi.json', {
    openapi: '3.1.0',
    info: { title: 'Hamyon API', version: '0.1.0' },
  });
  app.get('/docs', swaggerUI({ url: '/openapi.json' }));

  // --- Xatolar: hamma javob bir xil JSON formatda --------------------------
  app.notFound((c) => c.json({ error: 'not_found' }, 404));
  app.onError((err, c) => {
    if (err instanceof HTTPException) {
      return c.json({ error: err.message || 'http_error' }, err.status);
    }
    // Ichki xato tafsilotlari foydalanuvchiga ko'rsatilmaydi (xavfsizlik),
    // faqat logga yoziladi.
    console.error(err);
    return c.json({ error: 'internal_error' }, 500);
  });

  return app;
};
