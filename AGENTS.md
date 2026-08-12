<!-- BEGIN:nextjs-agent-rules -->
# This is NOT the Next.js you know

This version has breaking changes — APIs, conventions, and file structure may all differ from your training data. Read the relevant guide in `node_modules/next/dist/docs/` before writing any code. Heed deprecation notices.
<!-- END:nextjs-agent-rules -->

## Cursor Cloud specific instructions

FestFlow ("Chels Block Party") is a single Next.js 16 app (App Router, Turbopack) backed by a local Supabase stack. Standard scripts live in `package.json` (`dev`, `build`, `start`, `lint`). Dependencies (`npm install`) are refreshed automatically on VM startup.

### Backend: local Supabase (required for the schedule to load)
The app reads `festivals`/`sets` from Supabase using the anon key in the browser. Without Supabase running + env vars set, pages render but the schedule stays empty.

Docker and the Supabase CLI are pre-installed in the VM image but their daemon/containers are NOT running at session start. To bring the backend up:

1. Start the Docker daemon (it is not auto-started): `sudo dockerd > /tmp/dockerd.log 2>&1 &`, then wait a few seconds. If the CLI can't reach the socket as the `ubuntu` user, run `sudo chmod 666 /var/run/docker.sock`.
2. From the repo root, start Supabase: `supabase start` (first run pulls images and applies `supabase/migrations/*` + `supabase/seed.sql`). Get URLs/keys anytime with `supabase status`.
3. IMPORTANT non-obvious gotcha — grant anon read access. This newer local stack's default privileges do NOT give `anon`/`authenticated` `SELECT` on new `public` tables, and `festivals`/`sets` have RLS disabled with no grants in the migrations (the app assumes Supabase's classic "anon can read public tables" behavior). After every `supabase start` on a fresh DB or after `supabase db reset`, you MUST re-apply grants or the schedule will 401/permission-error:
   ```
   docker exec supabase_db_workspace psql -U postgres -d postgres \
     -c "GRANT SELECT ON ALL TABLES IN SCHEMA public TO anon, authenticated;" \
     -c "GRANT ALL ON ALL TABLES IN SCHEMA public TO service_role;" \
     -c "ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public GRANT SELECT ON TABLES TO anon, authenticated;" \
     -c "ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public GRANT ALL ON TABLES TO service_role;"
   ```

### Frontend env vars
`.env.local` (git-ignored) must point at the local Supabase stack. The local anon key is a fixed demo JWT, so these values are stable across restarts:
```
NEXT_PUBLIC_SUPABASE_URL=http://127.0.0.1:54321
NEXT_PUBLIC_SUPABASE_ANON_KEY=<ANON key from `supabase status`>
```

### Running / testing
- Dev server: `npm run dev` → http://localhost:3000 (`/` redirects to `/festival/kilby-block-party-2026`).
- Core flow to verify: the schedule grid renders real artists and tapping a set card adds it to "MY LINEUP" (persisted in `localStorage`, so selections survive day-tab switches).
- `npm run lint` currently reports pre-existing errors/warnings in `src/lib/cross-reference/*` and a hook warning; these are unrelated to environment setup.
- `npm run build` works (Google Fonts are fetched at build time, so network is required).

### Optional integrations (not needed for the core schedule/lineup product)
OCR upload, external scrapers, cron, and live weather read optional secrets: `OPENAI_API_KEY` (+ `OPENAI_BASE_URL`), `WEATHER_API_KEY` (falls back to mock data when unset), `SONGKICK_API_KEY`, `BANDSINTOWN_APP_ID`, `CRON_SECRET`. Add them as environment secrets only if you need those features.
