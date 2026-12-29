import { createClient } from "https://esm.sh/@supabase/supabase-js@2.49.1";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, apikey, content-type, x-client-info",
  "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
  "Content-Type": "application/json",
};
const json = (body: unknown, status = 200) => new Response(JSON.stringify(body), { status, headers: cors });
const env = (key: string) => {
  const value = Deno.env.get(key);
  if (!value) throw new Error("Missing server configuration");
  return value;
};
const supabaseURL = () => env("SUPABASE_URL");
const admin = () => createClient(supabaseURL(), env("SUPABASE_SERVICE_ROLE_KEY"), {
  auth: { persistSession: false, autoRefreshToken: false },
});
const callbackURL = () => `${supabaseURL()}/functions/v1/kroger-oauth/callback`;
const redirectApp = (status: string) =>
  new Response(null, { status: 302, headers: { ...cors, Location: `mylifeos://kroger/callback?status=${encodeURIComponent(status)}` } });

function encryptionKey(): Promise<CryptoKey> {
  const raw = env("KROGER_TOKEN_ENCRYPTION_KEY");
  if (!/^[0-9a-fA-F]{64}$/.test(raw)) throw new Error("Encryption key must be 32-byte hex");
  const bytes = new Uint8Array(raw.match(/.{2}/g)!.map((v) => parseInt(v, 16)));
  return crypto.subtle.importKey("raw", bytes, "AES-GCM", false, ["encrypt", "decrypt"]);
}
const b64 = (bytes: Uint8Array) => btoa(String.fromCharCode(...bytes));
const unb64 = (value: string) => Uint8Array.from(atob(value), (c) => c.charCodeAt(0));
async function encrypt(value: string): Promise<string> {
  const iv = crypto.getRandomValues(new Uint8Array(12));
  const cipher = await crypto.subtle.encrypt({ name: "AES-GCM", iv }, await encryptionKey(), new TextEncoder().encode(value));
  return `${b64(iv)}.${b64(new Uint8Array(cipher))}`;
}
async function decrypt(value: string): Promise<string> {
  const [iv, cipher] = value.split(".");
  if (!iv || !cipher) throw new Error("Invalid encrypted value");
  const plain = await crypto.subtle.decrypt({ name: "AES-GCM", iv: unb64(iv) }, await encryptionKey(), unb64(cipher));
  return new TextDecoder().decode(plain);
}
async function sha256(value: string): Promise<Uint8Array> {
  return new Uint8Array(await crypto.subtle.digest("SHA-256", new TextEncoder().encode(value)));
}
const base64URL = (bytes: Uint8Array) =>
  b64(bytes).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/g, "");
async function hashHex(value: string): Promise<string> {
  return Array.from(await sha256(value)).map((b) => b.toString(16).padStart(2, "0")).join("");
}
function randomToken(bytes = 32): string {
  return b64(crypto.getRandomValues(new Uint8Array(bytes))).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/g, "");
}
async function userFor(request: Request) {
  const auth = request.headers.get("Authorization") ?? "";
  if (!auth.startsWith("Bearer ")) return null;
  const { data, error } = await admin().auth.getUser(auth.slice(7));
  return error ? null : data.user;
}
async function tokenRequest(body: URLSearchParams) {
  const id = env("KROGER_CLIENT_ID"), secret = env("KROGER_CLIENT_SECRET");
  const response = await fetch("https://api.kroger.com/v1/connect/oauth2/token", {
    method: "POST",
    headers: {
      Authorization: `Basic ${btoa(`${id}:${secret}`)}`,
      "Content-Type": "application/x-www-form-urlencoded",
      Accept: "application/json",
    },
    body,
  });
  const data = await response.json().catch(() => ({}));
  if (!response.ok || typeof data.access_token !== "string") throw new Error("Kroger token exchange failed");
  return data;
}
async function saveTokens(userID: string, tokens: Record<string, unknown>, scopes: string[]) {
  const expiresIn = Number(tokens.expires_in);
  if (typeof tokens.access_token !== "string" || typeof tokens.refresh_token !== "string" ||
      !Number.isFinite(expiresIn) || expiresIn <= 0) throw new Error("Invalid Kroger token response");
  const db = admin();
  const { error } = await db.from("kroger_connections").upsert({
    user_id: userID,
    access_token_ciphertext: await encrypt(tokens.access_token),
    refresh_token_ciphertext: await encrypt(tokens.refresh_token),
    expires_at: new Date(Date.now() + expiresIn * 1000 - 60_000).toISOString(),
    scopes,
    updated_at: new Date().toISOString(),
  }, { onConflict: "user_id" });
  if (error) throw new Error("Unable to save Kroger connection");
}
async function validAccessToken(userID: string): Promise<string> {
  const db = admin();
  const { data: row, error } = await db.from("kroger_connections").select("*").eq("user_id", userID).maybeSingle();
  if (error || !row) throw new Error("Kroger account is not connected");
  if (Date.parse(row.expires_at) > Date.now()) return await decrypt(row.access_token_ciphertext);
  const refresh = await decrypt(row.refresh_token_ciphertext);
  try {
    const tokens = await tokenRequest(new URLSearchParams({
      grant_type: "refresh_token",
      refresh_token: refresh,
    }));
    await saveTokens(userID, tokens, row.scopes ?? []);
    return tokens.access_token as string;
  } catch {
    await db.from("kroger_connections").delete().eq("user_id", userID);
    throw new Error("Kroger authorization expired. Reconnect your Kroger account.");
  }
}
async function startAuthorization(userID: string) {
  const state = randomToken(32);
  const verifier = randomToken(48);
  const challenge = base64URL(await sha256(verifier));
  const db = admin();
  const { error } = await db.from("kroger_oauth_states").insert({
    state_hash: await hashHex(state),
    user_id: userID,
    verifier_ciphertext: await encrypt(verifier),
    expires_at: new Date(Date.now() + 10 * 60_000).toISOString(),
  });
  if (error) throw new Error("Unable to start Kroger authorization");
  const url = new URL("https://api.kroger.com/v1/connect/oauth2/authorize");
  url.search = new URLSearchParams({
    client_id: env("KROGER_CLIENT_ID"),
    response_type: "code",
    redirect_uri: callbackURL(),
    scope: "cart.basic:write product.compact profile.compact",
    state,
    code_challenge: challenge,
    code_challenge_method: "S256",
  }).toString();
  return { authorization_url: url.toString() };
}
async function callback(request: Request) {
  const params = new URL(request.url).searchParams;
  const code = params.get("code"), state = params.get("state");
  if (!code || !state || code.length > 2048 || state.length > 256) return redirectApp("failed");
  const db = admin();
  // DELETE ... RETURNING is atomic: a state can be consumed only once.
  const { data: pending, error } = await db.from("kroger_oauth_states").delete()
    .eq("state_hash", await hashHex(state)).gt("expires_at", new Date().toISOString())
    .select("user_id,verifier_ciphertext").maybeSingle();
  if (error || !pending) return redirectApp("invalid_state");
  try {
    const verifier = await decrypt(pending.verifier_ciphertext);
    const tokens = await tokenRequest(new URLSearchParams({
      grant_type: "authorization_code",
      code,
      redirect_uri: callbackURL(),
      code_verifier: verifier,
    }));
    await saveTokens(pending.user_id, tokens, ["cart.basic:write", "product.compact", "profile.compact"]);
    return redirectApp("connected");
  } catch {
    return redirectApp("failed");
  }
}
async function handle(request: Request) {
  if (request.method === "OPTIONS") return new Response("ok", { headers: cors });
  const url = new URL(request.url);
  if (request.method === "GET" && url.pathname.endsWith("/callback")) return await callback(request);
  if (request.method !== "POST") return json({ error: "Method not allowed" }, 405);
  const user = await userFor(request);
  if (!user) return json({ error: "Authentication required" }, 401);
  const body = await request.json().catch(() => null);
  if (!body || typeof body.action !== "string") return json({ error: "Invalid request" }, 400);
  const db = admin();
  try {
    if (body.action === "start") return json(await startAuthorization(user.id));
    if (body.action === "status") {
      const { data, error } = await db.from("kroger_connections").select("expires_at,scopes,updated_at")
        .eq("user_id", user.id).maybeSingle();
      if (error) throw new Error("Unable to read connection");
      return json({ connected: !!data, expires_at: data?.expires_at ?? null, scopes: data?.scopes ?? [] });
    }
    if (body.action === "disconnect") {
      const { error } = await db.from("kroger_connections").delete().eq("user_id", user.id);
      if (error) throw new Error("Unable to disconnect");
      return json({ disconnected: true });
    }
    if (body.action === "cart") {
      if (!Array.isArray(body.items) || body.items.length < 1 || body.items.length > 50) {
        return json({ error: "Cart must contain 1–50 items" }, 400);
      }
      const merged = new Map<string, { upc: string; quantity: number; modality: string }>();
      for (const item of body.items) {
        if (!item || typeof item.upc !== "string" || !/^\d{8,14}$/.test(item.upc) ||
            !Number.isInteger(item.quantity) || item.quantity < 1 || item.quantity > 99 ||
            !["PICKUP", "DELIVERY", "SHIP"].includes(item.modality)) {
          return json({ error: "Each cart item needs a valid UPC, quantity (1–99), and modality" }, 400);
        }
        const key = `${item.upc}:${item.modality}`;
        const prior = merged.get(key);
        const quantity = (prior?.quantity ?? 0) + item.quantity;
        if (quantity > 99) return json({ error: "Combined quantity for a product cannot exceed 99" }, 400);
        merged.set(key, { upc: item.upc, quantity, modality: item.modality });
      }
      const accessToken = await validAccessToken(user.id);
      const upstream = await fetch("https://api.kroger.com/v1/cart/add", {
        method: "PUT",
        headers: { Authorization: `Bearer ${accessToken}`, Accept: "application/json", "Content-Type": "application/json" },
        body: JSON.stringify({ items: [...merged.values()] }),
      });
      if (upstream.status === 204) return new Response(null, { status: 204, headers: cors });
      if (upstream.status === 401) {
        await db.from("kroger_connections").delete().eq("user_id", user.id);
        return json({ error: "Kroger authorization expired. Reconnect your account." }, 401);
      }
      return json({ error: "Kroger could not add these items. Review your cart and try again." }, 502);
    }
    return json({ error: "Unsupported action" }, 400);
  } catch (error) {
    const message = error instanceof Error ? error.message : "Kroger service unavailable";
    const status = message.includes("not connected") || message.includes("Reconnect") ? 409 : 502;
    return json({ error: message }, status);
  }
}
Deno.serve((request) => handle(request).catch(() => json({ error: "Kroger service unavailable" }, 500)));
