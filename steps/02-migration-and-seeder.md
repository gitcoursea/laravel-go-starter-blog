# Step 02 — SQL Migration & Idempotent Seeder

## Objective
Turn the Entity model into **real SQL tables** and seed demo content in a way that is safe to run twice.

## Tasks
1. Create `database/migrations/2026_01_01_000001_create_blog_tables.go` (`package migrations`):
   - register it in `init()`: `register("2026_01_01_000001_create_blog_tables", createBlogTables)`;
   - run `CREATE TABLE IF NOT EXISTS` for `categories`, `authors`, `posts` through the given `Exec` function;
   - columns are the snake_case projection of the entity wire names (`sortOrder` -> `sort_order`, `publishedAt` -> `published_at`, `categoryId` -> `category_id`, `authorId` -> `author_id`, plus `created_at`/`updated_at`);
   - `slug` is `UNIQUE` in all three tables; `posts.status` has `CHECK ("status" IN ('draft', 'published'))`;
   - `posts.category_id` and `posts.author_id` are foreign keys (`REFERENCES`), plus at least one `CREATE INDEX`;
   - stay portable: TEXT ids, no `AUTOINCREMENT`, `SERIAL`, `ENGINE=` or `PRAGMA`.
2. Create `database/seeders/blog_seeder.go` (`package seeders`), registered with `register("blog_seeder", ...)`:
   - seed the exact rows from the *Seed data* table in [`starter/BLOG_BRIEF.md`](../starter/BLOG_BRIEF.md): 2 categories, 1 author, 3 published posts and 1 draft post;
   - be idempotent: `INSERT ... ON CONFLICT (slug) DO NOTHING`, resolve foreign keys by slug with a sub-select, never `DELETE`/`DROP`;
   - use ULID-style ids (26 characters from `0-9A-HJKMNP-TV-Z`) and write `"published"` / `"draft"` as string literals.
3. Compile and commit:
   ```sh
   go vet ./database/...   # optional when Go is installed
   git add database
   git commit -m "feat(database): add blog migration and idempotent seeder"
   ```

## Acceptance Criteria
- Migration creates the three tables with unique slugs, two foreign keys, a status CHECK and an index.
- Seeder is idempotent, non-destructive and contains 2 categories, 1 author, 3 published posts, 1 draft post.
- Both files are committed (and `go vet ./database/...` passes when Go >= 1.22 is installed).

## Verify
```sh
sh verify/run.sh
```
