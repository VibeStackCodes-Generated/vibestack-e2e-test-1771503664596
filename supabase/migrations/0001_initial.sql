CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

CREATE TABLE IF NOT EXISTS "recipes" (
  "id" UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  "title" TEXT NOT NULL,
  "slug" TEXT NOT NULL,
  "description" TEXT,
  "instructions" TEXT NOT NULL,
  "prep_time_minutes" INTEGER,
  "cook_time_minutes" INTEGER,
  "total_time_minutes" INTEGER,
  "servings" INTEGER,
  "image_url" TEXT,
  "source_url" TEXT,
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updated_at" TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TRIGGER trg_recipes_updated_at BEFORE UPDATE ON "recipes" FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TABLE IF NOT EXISTS "recipe_tags" (
  "id" UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  "name" TEXT NOT NULL,
  "slug" TEXT NOT NULL,
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updated_at" TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TRIGGER trg_recipe_tags_updated_at BEFORE UPDATE ON "recipe_tags" FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TABLE IF NOT EXISTS "ingredients" (
  "id" UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  "recipe_id" UUID NOT NULL REFERENCES "recipes"("id") ON DELETE CASCADE,
  "position" INTEGER NOT NULL DEFAULT 0,
  "quantity" TEXT,
  "unit" TEXT,
  "ingredient" TEXT NOT NULL,
  "note" TEXT,
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updated_at" TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_ingredients_recipe_id ON "ingredients" ("recipe_id");

CREATE TRIGGER trg_ingredients_updated_at BEFORE UPDATE ON "ingredients" FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TABLE IF NOT EXISTS "recipe_tag_links" (
  "id" UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  "recipe_id" UUID NOT NULL REFERENCES "recipes"("id") ON DELETE CASCADE,
  "tag_id" UUID NOT NULL REFERENCES "recipe_tags"("id") ON DELETE CASCADE,
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updated_at" TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_recipe_tag_links_recipe_id ON "recipe_tag_links" ("recipe_id");

CREATE INDEX idx_recipe_tag_links_tag_id ON "recipe_tag_links" ("tag_id");

CREATE TRIGGER trg_recipe_tag_links_updated_at BEFORE UPDATE ON "recipe_tag_links" FOR EACH ROW EXECUTE FUNCTION update_updated_at();



-- Stats function for recipes

CREATE OR REPLACE FUNCTION get_recipes_stats()
RETURNS TABLE(total_count bigint, avg_total_time_minutes numeric, sum_total_time_minutes numeric)
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT
    count(*)::bigint,
    avg(total_time_minutes)::numeric,
    sum(total_time_minutes)::numeric
  FROM public.recipes;
$$;