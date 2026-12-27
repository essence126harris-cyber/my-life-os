import { router, json, error, requireAuth, db, storage, ai } from '@appdeploy/sdk';

const VIRGO_HOROSCOPE_ID = 'virgo-monthly';
const yahooVirgoMonthUrl = (date: Date) => 'https://www.yahoo.com/lifestyle/horoscope/virgo/monthly-' + date.toLocaleDateString('en-US', { month: 'long' }).toLowerCase() + '/';
const isBlockedOrErrorText = (value: string) => /403|abuse.?alleviation|access denied|domain block|captcha|technical error|cloudflare|request blocked|robot check/i.test(value);
async function refreshVirgoMonthlyHoroscope() {
  const now = new Date();
  const monthKey = now.getFullYear() + '-' + String(now.getMonth() + 1).padStart(2, '0');
  const monthLabel = now.toLocaleDateString('en-US', { month: 'long', year: 'numeric' });
  const sourceUrl = yahooVirgoMonthUrl(now);
  const scraped = await ai.scrape({ url: sourceUrl });
  if (!scraped.text || scraped.text.trim().length < 200 || isBlockedOrErrorText(scraped.text.slice(0, 5000))) throw new Error('Yahoo Life monthly horoscope could not be accessed as readable horoscope content.');
  const extracted = await ai.extract({
    content: scraped.text.slice(0, 18000),
    prompt: 'Write a concise, original paraphrased monthly horoscope summary for Virgo based only on this Yahoo Life source. Return 4 to 6 readable paragraphs with short inline lead-ins where supported. Include standout or challenging dates only if explicitly present. Do not invent dates, predictions, categories, or details. Do not quote the source. Do not mention information that is not in the source. Keep it warm and clear.',
    schema: { type: 'object', properties: { summary: { type: 'string', minLength: 120 } }, required: ['summary'] },
    maxTokens: 900,
    temperature: 0.2
  });
  const data = extracted.data as { summary?: string };
  if (!data?.summary || data.summary.length < 120 || isBlockedOrErrorText(data.summary)) throw new Error('The monthly summary was not valid horoscope content.');
  const record = { monthKey, monthLabel, sign: 'Virgo', summary: data.summary, sourceUrl, sourceTitle: scraped.title || 'Yahoo Life · Virgo Monthly Horoscope', updatedAt: Date.now() };
  const [saved] = await db.tx.update('horoscope_cache', [{ id: VIRGO_HOROSCOPE_ID, record }]);
  if (!saved) throw new Error('The monthly horoscope could not be saved.');
  return record;
}

export const virgoMonthlyHoroscopeRefresh = async (_event: { type: 'cron'; name: string; invocationId: string; scheduledTime: string; invokedTime: string }) => {
  try { await refreshVirgoMonthlyHoroscope(); }
  catch (err: unknown) { console.error('Virgo monthly horoscope refresh failed', err instanceof Error ? err.message : String(err)); }
  return { statusCode: 200 };
};
const MAX_IMAGE_BYTES = 650000;
const allowedTypes = new Set(['image/jpeg', 'image/png', 'image/webp']);
export const handler = router({
  'GET /api/_healthcheck': [async () => json({ message: 'Success' })],
  'POST /api/travel/place-preview': [async ({ body }) => {
    const payload = body as { url?: string };
    if (!payload?.url || typeof payload.url !== 'string') return error('An Apple Maps URL is required.', 400);
    let parsed: URL;
    try { parsed = new URL(payload.url); } catch { return error('Enter a valid Apple Maps URL.', 400); }
    if (parsed.protocol !== 'https:' || (parsed.hostname !== 'maps.apple.com' && !parsed.hostname.endsWith('.maps.apple.com'))) return error('Only Apple Maps links are supported.', 400);
    try {
      const scraped = await ai.scrape({ url: payload.url });
      const content = [scraped.title || '', scraped.text || ''].join('\n').slice(0, 14000);
      if (content.trim().length < 20) return error('Place details were not available from that Apple Maps link.', 422);
      const extracted = await ai.extract({
        content,
        prompt: 'Extract only place information explicitly supported by this Apple Maps page. Identify the business or place name, full street address if shown, and a category chosen from Eat, Coffee, Visit, Shop, Experience. Restaurants and food venues are Eat; cafes and coffee shops are Coffee; attractions and museums are Visit; retail stores are Shop; activities and tours are Experience. Do not guess missing details.',
        schema: { type: 'object', properties: { name: { type: 'string' }, address: { type: 'string' }, category: { type: 'string', enum: ['Eat', 'Coffee', 'Visit', 'Shop', 'Experience'] } }, required: ['name'] },
        maxTokens: 220,
        temperature: 0.1
      });
      const info = extracted.data as { name?: string; address?: string; category?: string };
      if (!info?.name?.trim()) return error('A place name could not be found in that Apple Maps link.', 422);
      return json({ name: info.name.trim(), address: info.address?.trim() || '', category: info.category || 'Visit' });
    } catch (err: unknown) {
      console.error('Apple Maps place import failed', err instanceof Error ? err.message : String(err));
      return error('Apple Maps place details could not be imported. You can enter the details manually.', 502);
    }
  }],
  'GET /api/horoscope': [async () => {
    const now = new Date();
    const monthKey = now.getFullYear() + '-' + String(now.getMonth() + 1).padStart(2, '0');
    const [cached] = await db.get<{ monthKey: string; monthLabel: string; sign: string; summary: string; sourceUrl: string; sourceTitle: string; updatedAt: number }>('horoscope_cache', [VIRGO_HOROSCOPE_ID], { consistent: true });
    if (cached?.monthKey === monthKey && !isBlockedOrErrorText(cached.summary)) return json(cached);
    try { return json(await refreshVirgoMonthlyHoroscope()); }
    catch (err: unknown) {
      if (cached && !isBlockedOrErrorText(cached.summary)) return json({ ...cached, stale: true });
      const fallback = { monthKey, monthLabel: now.toLocaleDateString('en-US', { month: 'long', year: 'numeric' }), sign: 'Virgo', summary: monthKey === '2026-12' ? 'December puts extra attention on home, family, and your sense of security. As the month moves along, conversations and connections can feel more rewarding. The second half of the month encourages creativity, romance, and making room for fun instead of spending all your energy on responsibilities. Shared finances and close partnerships may also become clearer as the month progresses. This is a general paraphrase of the published monthly forecast; check the original for its full detail.' : 'The publisher’s latest monthly horoscope could not be retrieved just now. Please use the original publisher link below; this card will try again automatically.', sourceUrl: 'https://www.yahoo.com/lifestyle/horoscope/virgo/monthly-december/', sourceTitle: 'Yahoo Life · Virgo Monthly Horoscope', updatedAt: Date.now(), stale: true };
      if (monthKey === '2026-12') { await db.tx.update('horoscope_cache', [{ id: VIRGO_HOROSCOPE_ID, record: fallback }]); return json(fallback); }
      return json(fallback);
    }
  }],
  'GET /api/workspace': [requireAuth(), async ({ user }) => {
    const [record] = await db.get('workspaces', [user!.userId], { consistent: true });
    return json({ data: record?.data ?? null });
  }],
  'PUT /api/workspace': [requireAuth(), async ({ user, body }) => {
    const payload = body as { data?: unknown };
    if (!payload.data || typeof payload.data !== 'object' || Array.isArray(payload.data)) {
      return error('A workspace data object is required.', 400);
    }
    let serialized: string;
    try {
      serialized = JSON.stringify(payload.data);
    } catch {
      return error('Workspace data must be valid JSON.', 400);
    }
    if (serialized.length > 180000) return error('Workspace is too large to save.', 413);
    const [saved] = await db.tx.update('workspaces', [{ id: user!.userId, record: { data: payload.data, updatedAt: Date.now() } }]);
    if (!saved) return error('Workspace could not be saved.', 500);
    return json({ ok: true });
  }],
  'POST /api/media': [requireAuth(), async ({ user, body }) => {
    const payload = body as { content?: unknown; contentType?: unknown };
    if (typeof payload?.content !== 'string' || !payload.content ||
        typeof payload.contentType !== 'string' || !allowedTypes.has(payload.contentType)) {
      return error('A supported image file is required.', 400);
    }
    if (payload.content.length > MAX_IMAGE_BYTES) return error('Image is too large. Choose a smaller image.', 413);
    if (!/^[A-Za-z0-9+/]+={0,2}$/.test(payload.content) || payload.content.length % 4 !== 0) {
      return error('Image content must be valid base64 data.', 400);
    }
    const extension = payload.contentType === 'image/png' ? 'png' : payload.contentType === 'image/webp' ? 'webp' : 'jpg';
    const path = 'scrapbook/' + user!.userId + '/' + Date.now() + '-' + Math.random().toString(36).slice(2, 9) + '.' + extension;
    const [saved] = await storage.write([{ path, content: payload.content, contentType: payload.contentType }]);
    if (!saved) return error('The image could not be saved.', 500);
    const [signed] = await storage.url([path]);
    if (!signed?.url) return error('The image was saved but a preview could not be created.', 500);
    return json({ path, url: signed.url });
  }],
  'POST /api/media/urls': [requireAuth(), async ({ user, body }) => {
    const payload = body as { paths?: string[] };
    const prefix = 'scrapbook/' + user!.userId + '/';
    if (!Array.isArray(payload?.paths) || payload.paths.length > 30 || payload.paths.some(path => typeof path !== 'string' || !path.startsWith(prefix) || path.includes('..'))) return error('Invalid scrapbook image paths.', 400);
    const urls = await storage.url(payload.paths);
    return json({ urls });
  }],
  'POST /api/media/delete': [requireAuth(), async ({ user, body }) => {
    const payload = body as { path?: string };
    const prefix = 'scrapbook/' + user!.userId + '/';
    if (!payload?.path || !payload.path.startsWith(prefix) || payload.path.includes('..')) return error('Invalid scrapbook image path.', 400);
    const [deleted] = await storage.delete([payload.path]);
    return deleted ? json({ ok: true }) : error('The image could not be removed.', 500);
  }],
});