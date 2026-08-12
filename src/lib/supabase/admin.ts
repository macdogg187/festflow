import { createClient } from "@supabase/supabase-js";

/**
 * Privileged server-only client. Bypasses RLS so scrape/review routes can
 * write catalog and admin tables after RLS is enabled.
 *
 * Never import this from a Client Component.
 */
export function createAdminClient() {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL ?? "";
  const key = process.env.SUPABASE_SERVICE_ROLE_KEY ?? "";

  if (!url || !key) {
    throw new Error(
      "SUPABASE_SERVICE_ROLE_KEY is required for scrape and review operations when RLS is enabled"
    );
  }

  return createClient(url, key, {
    auth: {
      autoRefreshToken: false,
      persistSession: false,
    },
  });
}
