# Step 05 — Verified Competency Artifact

## Objective
Write down what you built as a reusable skill that another engineer or AI agent can follow, anchored to **real commits** in this repository.

## Tasks
1. Find the SHA of the commit that added the entity file (or the handler / the test):
   ```sh
   git log --diff-filter=A --format=%h --abbrev=7 -- entity/blog.entity.json
   ```
2. Create `output/SKILL.md` with exactly these headings:
   - `# Laravel Go Blog Competency`
   - `## Verified Architecture` — Laravel Go + Entity v3 (`urn:smarty-cab:entity:3`) + SSR `html/template`; cite `entity/blog.entity.json`, `internal/web/blog.go` and `tests/feature/blog_test.go`.
   - `## Security Checklist` — at least 5 checked items (`- [x] ...`): draft isolation (list + detail 404), `html/template` auto-escaping with no `template.HTML` on untrusted input, Entity v3 as the single source of truth, parameterised SQL with idempotent seeding, `text/template` banned.
   - `## 12-Factor Notes` — config from the environment (`.env.example`), stateless processes, dev/prod parity (same DDL on SQLite and PostgreSQL), logs to stdout.
   - `## Completion Evidence` — the real 7-character SHA from step 1.
3. Commit:
   ```sh
   git add output/SKILL.md
   git commit -m "docs(skill): add verified blog competency artifact"
   ```

## Acceptance Criteria
- All five headings present; mentions `urn:smarty-cab:entity:3`, `html/template` and `draft`.
- Cites the three key files and has >= 5 `- [x]` checklist items.
- Contains the real SHA of the commit that added `entity/blog.entity.json`, `internal/web/blog.go` or `tests/feature/blog_test.go`.

## Verify
```sh
sh verify/run.sh
```

Expected final output: `5/5 PASSED — COURSE COMPLETED`.
