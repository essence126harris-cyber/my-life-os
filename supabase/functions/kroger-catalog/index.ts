import { serve } from "https://deno.land/std@0.224.0/http/server.ts";

const headers = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, apikey, content-type, x-client-info",
  "Access-Control-Allow-Methods": "GET, OPTIONS",
  "Content-Type": "application/json",
};
const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers });

async function catalogToken(): Promise<string> {
  const id = Deno.env.get("KROGER_CLIENT_ID");
  const secret = Deno.env.get("KROGER_CLIENT_SECRET");
  if (!id || !secret) throw new Error("Kroger server credentials missing");
  const response = await fetch("https://api.kroger.com/v1/connect/oauth2/token", {
    method: "POST",
    headers: {
      Authorization: `Basic ${btoa(`${id}:${secret}`)}`,
      "Content-Type": "application/x-www-form-urlencoded",
    },
    body: new URLSearchParams({ grant_type: "client_credentials", scope: "product.compact" }),
  });
  if (!response.ok) throw new Error("Kroger catalog token request failed");
  const result = await response.json();
  if (typeof result.access_token !== "string") throw new Error("Kroger access token missing");
  return result.access_token;
}

serve(async (request) => {
  if (request.method === "OPTIONS") return new Response("ok", { headers });
  if (request.method !== "GET") return json({ error: "Method not allowed" }, 405);
  try {
    const params = new URL(request.url).searchParams;
    const action = params.get("action");
    const token = await catalogToken();
    let target: URL;
    if (action === "locations") {
      const zip = (params.get("zipCode") ?? "").replace(/\D/g, "");
      if (!/^\d{5}$/.test(zip)) return json({ error: "A valid five-digit ZIP code is required." }, 400);
      target = new URL("https://api.kroger.com/v1/locations");
      target.searchParams.set("filter.zipCode", zip);
      target.searchParams.set("filter.limit", "10");
    } else if (action === "products") {
      const term = (params.get("term") ?? "").trim().slice(0, 100);
      const locationId = (params.get("locationId") ?? "").trim().slice(0, 64);
      if (!term || !locationId) return json({ error: "A search term and store are required." }, 400);
      target = new URL("https://api.kroger.com/v1/products");
      target.searchParams.set("filter.term", term);
      target.searchParams.set("filter.locationId", locationId);
      target.searchParams.set("filter.limit", "20");
    } else return json({ error: "Unsupported catalog action." }, 400);
    const upstream = await fetch(target, { headers: { Authorization: `Bearer ${token}`, Accept: "application/json" } });
    return json(await upstream.json(), upstream.status);
  } catch {
    return json({ error: "Kroger catalog service unavailable." }, 502);
  }
});
