-- Restore API access after RLS was enabled without policies.
-- With RLS on and no policy, Postgres returns zero rows to anon/authenticated
-- (the data is still there; the publishable key just cannot see it).

-- ---------------------------------------------------------------------------
-- Catalog tables: public read, writes only via service_role (bypasses RLS)
-- ---------------------------------------------------------------------------
ALTER TABLE festivals ENABLE ROW LEVEL SECURITY;
ALTER TABLE sets ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public can read festivals" ON festivals;
CREATE POLICY "Public can read festivals"
  ON festivals
  FOR SELECT
  TO anon, authenticated
  USING (true);

DROP POLICY IF EXISTS "Public can read sets" ON sets;
CREATE POLICY "Public can read sets"
  ON sets
  FOR SELECT
  TO anon, authenticated
  USING (true);

GRANT SELECT ON festivals TO anon, authenticated;
GRANT SELECT ON sets TO anon, authenticated;

-- ---------------------------------------------------------------------------
-- User-owned tables
-- ---------------------------------------------------------------------------
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_schedules ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can view own profile" ON profiles;
CREATE POLICY "Users can view own profile"
  ON profiles
  FOR SELECT
  TO authenticated
  USING ((SELECT auth.uid()) = user_id);

DROP POLICY IF EXISTS "Users can insert own profile" ON profiles;
CREATE POLICY "Users can insert own profile"
  ON profiles
  FOR INSERT
  TO authenticated
  WITH CHECK ((SELECT auth.uid()) = user_id);

DROP POLICY IF EXISTS "Users can update own profile" ON profiles;
CREATE POLICY "Users can update own profile"
  ON profiles
  FOR UPDATE
  TO authenticated
  USING ((SELECT auth.uid()) = user_id)
  WITH CHECK ((SELECT auth.uid()) = user_id);

DROP POLICY IF EXISTS "Users manage own schedule" ON user_schedules;
DROP POLICY IF EXISTS "Users can view own schedule" ON user_schedules;
CREATE POLICY "Users can view own schedule"
  ON user_schedules
  FOR SELECT
  TO authenticated
  USING ((SELECT auth.uid()) = user_id);

DROP POLICY IF EXISTS "Users can insert own schedule" ON user_schedules;
CREATE POLICY "Users can insert own schedule"
  ON user_schedules
  FOR INSERT
  TO authenticated
  WITH CHECK ((SELECT auth.uid()) = user_id);

DROP POLICY IF EXISTS "Users can delete own schedule" ON user_schedules;
CREATE POLICY "Users can delete own schedule"
  ON user_schedules
  FOR DELETE
  TO authenticated
  USING ((SELECT auth.uid()) = user_id);

GRANT SELECT, INSERT, UPDATE, DELETE ON profiles TO authenticated;
GRANT SELECT, INSERT, DELETE ON user_schedules TO authenticated;

-- ---------------------------------------------------------------------------
-- Admin / scrape internals: no public policies.
-- Server routes must use the service_role key, which bypasses RLS.
-- ---------------------------------------------------------------------------
ALTER TABLE set_time_sources ENABLE ROW LEVEL SECURITY;
ALTER TABLE set_time_reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE scrape_jobs ENABLE ROW LEVEL SECURITY;
