import { createClient } from "https://esm.sh/@supabase/supabase-js@2.49.1";

const headers = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, apikey, content-type, x-client-info",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Content-Type": "application/json",
};
const json = (body: unknown, status = 200) => new Response(JSON.stringify(body), { status, headers });
const env = (key: string) => {
  const value = Deno.env.get(key);
  if (!value) throw new Error("Plaid server configuration missing");
  return value;
};
const admin = () => createClient(env("SUPABASE_URL"), env("SUPABASE_SERVICE_ROLE_KEY"), {
  auth: { persistSession: false, autoRefreshToken: false },
});
const plaidBase = () => {
  const environment = (Deno.env.get("PLAID_ENV") ?? "sandbox").toLowerCase();
  if (environment !== "sandbox") throw new Error("This integration is locked to Plaid Sandbox");
  return "https://sandbox.plaid.com";
};
function encryptionKey(): Promise<CryptoKey> {
  const raw = env("PLAID_TOKEN_ENCRYPTION_KEY");
  if (!/^[0-9a-fA-F]{64}$/.test(raw)) throw new Error("Plaid encryption key must be 32-byte hex");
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
  if (!iv || !cipher) throw new Error("Invalid encrypted token");
  const plain = await crypto.subtle.decrypt({ name: "AES-GCM", iv: unb64(iv) }, await encryptionKey(), unb64(cipher));
  return new TextDecoder().decode(plain);
}
async function userFor(request: Request) {
  const authorization = request.headers.get("Authorization") ?? "";
  if (!authorization.startsWith("Bearer ")) return null;
  const { data, error } = await admin().auth.getUser(authorization.slice(7));
  return error ? null : data.user;
}
async function plaid(path: string, body: Record<string, unknown>) {
  const response = await fetch(plaidBase() + path, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ client_id: env("PLAID_CLIENT_ID"), secret: env("PLAID_SECRET"), ...body }),
  });
  const data = await response.json().catch(() => ({}));
  if (!response.ok) throw new Error("Plaid request failed");
  return data as Record<string, any>;
}
async function ownedConnection(userID: string, itemID?: string) {
  let query = admin().from("plaid_connections").select("*").eq("user_id", userID);
  if (itemID) query = query.eq("item_id", itemID);
  const { data, error } = await query;
  if (error) throw new Error("Unable to read Plaid connection");
  return data ?? [];
}
async function handle(request: Request) {
  if (request.method === "OPTIONS") return new Response("ok", { headers });
  if (request.method !== "POST") return json({ error: "Method not allowed" }, 405);
  const user = await userFor(request);
  if (!user) return json({ error: "Authentication required" }, 401);
  const body = await request.json().catch(() => null);
  if (!body || typeof body.action !== "string") return json({ error: "Invalid request" }, 400);
  try {
    if (body.action === "link_token") {
      const result = await plaid("/link/token/create", {
        user: { client_user_id: user.id },
        client_name: "My Life OS",
        products: ["transactions"],
        country_codes: ["US"],
        language: "en",
        transactions: { days_requested: 90 },
      });
      if (typeof result.link_token !== "string") throw new Error("Plaid link token missing");
      return json({ link_token: result.link_token, expiration: result.expiration });
    }
    if (body.action === "exchange") {
      if (typeof body.public_token !== "string" || body.public_token.length > 2048) {
        return json({ error: "A valid public token is required" }, 400);
      }
      const exchanged = await plaid("/item/public_token/exchange", { public_token: body.public_token });
      if (typeof exchanged.access_token !== "string" || typeof exchanged.item_id !== "string") {
        throw new Error("Plaid exchange response invalid");
      }
      const metadata = body.institution && typeof body.institution === "object" ? body.institution : {};
      const { error } = await admin().from("plaid_connections").upsert({
        user_id: user.id,
        item_id: exchanged.item_id,
        access_token_ciphertext: await encrypt(exchanged.access_token),
        institution_id: typeof metadata.institution_id === "string" ? metadata.institution_id.slice(0, 128) : null,
        institution_name: typeof metadata.name === "string" ? metadata.name.slice(0, 160) : null,
        products: ["transactions"],
        updated_at: new Date().toISOString(),
      }, { onConflict: "item_id" });
      if (error) throw new Error("Unable to store Plaid connection");
      return json({ connected: true, item_id: exchanged.item_id });
    }
    if (body.action === "accounts" || body.action === "transactions" || body.action === "disconnect") {
      if (typeof body.item_id !== "string" || body.item_id.length > 128) {
        return json({ error: "A valid connection is required" }, 400);
      }
      const rows = await ownedConnection(user.id, body.item_id);
      if (!rows.length) return json({ error: "Connection not found" }, 404);
      const row = rows[0];
      const accessToken = await decrypt(row.access_token_ciphertext);
      if (body.action === "accounts") {
        const result = await plaid("/accounts/balance/get", { access_token: accessToken });
        return json({
          accounts: (result.accounts ?? []).map((account: any) => ({
            account_id: account.account_id,
            name: account.name,
            official_name: account.official_name,
            type: account.type,
            subtype: account.subtype,
            mask: account.mask,
            balances: account.balances,
          })),
        });
      }
      if (body.action === "transactions") {
        const end = new Date();
        const start = new Date(end.getTime() - 90 * 86400000);
        const result = await plaid("/transactions/get", {
          access_token: accessToken,
          start_date: start.toISOString().slice(0, 10),
          end_date: end.toISOString().slice(0, 10),
          options: { count: 100, offset: 0 },
        });
        return json({
          transactions: (result.transactions ?? []).map((transaction: any) => ({
            transaction_id: transaction.transaction_id,
            account_id: transaction.account_id,
            date: transaction.date,
            name: transaction.name,
            merchant_name: transaction.merchant_name,
            amount: transaction.amount,
            category: transaction.personal_finance_category?.primary ?? null,
            pending: transaction.pending,
          })),
          total_transactions: result.total_transactions ?? 0,
        });
      }
      const removed = await plaid("/item/remove", { access_token: accessToken });
      const { error } = await admin().from("plaid_connections").delete().eq("user_id", user.id).eq("item_id", body.item_id);
      if (error) throw new Error("Unable to delete Plaid connection");
      return json({ disconnected: true, request_id: removed.request_id ?? null });
    }
    return json({ error: "Unsupported action" }, 400);
  } catch {
    // Never return provider payloads, credentials, tokens, or raw exception details.
    return json({ error: "Plaid Sandbox request failed. Check server configuration and connection status." }, 502);
  }
}
Deno.serve((request) => handle(request).catch(() => json({ error: "Plaid service unavailable" }, 500)));
