// =============================================================================
// app.test.ts - HTTP DARAJASIDAGI TESTLAR
// =============================================================================
// `exports.default.fetch` - worker'ga haqiqiy HTTP so'rov yuborish
// (Flutter'dagi `pumpHamyonApp` bilan butun ilovani test qilishga o'xshaydi).
// =============================================================================

import { exports } from 'cloudflare:workers';
import { describe, expect, it } from 'vitest';

const request = (path: string, init?: RequestInit) =>
  exports.default.fetch(new Request(`https://api.test${path}`, init));

describe('GET /health', () => {
  it('server va baza ishlayotganini qaytaradi', async () => {
    const res = await request('/health');

    expect(res.status).toBe(200);
    const body = await res.json<{ status: string; database: string; time: number }>();
    expect(body.status).toBe('ok');
    expect(body.database).toBe('ok');
    expect(body.time).toBeTypeOf('number');
  });
});

describe('CORS', () => {
  it("ruxsat berilgan manzilga Access-Control-Allow-Origin qaytadi", async () => {
    const res = await request('/health', {
      headers: { Origin: 'http://localhost:7206' },
    });
    expect(res.headers.get('access-control-allow-origin')).toBe(
      'http://localhost:7206',
    );
  });

  it('begona manzilga ruxsat berilmaydi', async () => {
    const res = await request('/health', {
      headers: { Origin: 'https://evil.example' },
    });
    expect(res.headers.get('access-control-allow-origin')).toBeNull();
  });
});

describe('Xatolar va hujjat', () => {
  it("mavjud bo'lmagan yo'l - JSON 404", async () => {
    const res = await request('/yoq');
    expect(res.status).toBe(404);
    expect(await res.json()).toEqual({ error: 'not_found' });
  });

  it('OpenAPI hujjatida /health bor', async () => {
    const res = await request('/openapi.json');
    expect(res.status).toBe(200);
    const doc = await res.json<{ openapi: string; paths: Record<string, unknown> }>();
    expect(doc.openapi).toBe('3.1.0');
    expect(doc.paths).toHaveProperty('/health');
  });

  it('xavfsizlik header\'lari qo\'yiladi', async () => {
    const res = await request('/health');
    expect(res.headers.get('x-content-type-options')).toBe('nosniff');
  });
});
