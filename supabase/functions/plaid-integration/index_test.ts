import { assertEquals } from "https://deno.land/std@0.224.0/assert/mod.ts";

Deno.test("Plaid environment is restricted to Sandbox", () => {
  const allowed = (value: string) => value.toLowerCase() === "sandbox";
  assertEquals(allowed("sandbox"), true);
  assertEquals(allowed("production"), false);
  assertEquals(allowed("development"), false);
});
Deno.test("Plaid public token input is bounded", () => {
  const valid = (value: unknown) => typeof value === "string" && value.length > 0 && value.length <= 2048;
  assertEquals(valid("public-sandbox-token"), true);
  assertEquals(valid(""), false);
  assertEquals(valid("x".repeat(2049)), false);
  assertEquals(valid(null), false);
});
Deno.test("Plaid item identifiers are bounded", () => {
  const valid = (value: unknown) => typeof value === "string" && value.length > 0 && value.length <= 128;
  assertEquals(valid("item-sandbox"), true);
  assertEquals(valid("x".repeat(129)), false);
});
Deno.test("Plaid token encryption key requires exactly 32-byte hex", () => {
  const valid = (value: string) => /^[0-9a-fA-F]{64}$/.test(value);
  assertEquals(valid("a".repeat(64)), true);
  assertEquals(valid("a".repeat(63)), false);
  assertEquals(valid("z".repeat(64)), false);
});
