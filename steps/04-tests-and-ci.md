# Step 04 — Feature Tests, Smoke Script & Cross-Platform CI

## Objective
Prove the blog behaves — drafts stay private, filters work, output is escaped — and make every push re-prove it on any Git platform.

## Tasks
1. Write `tests/feature/blog_test.go` (`package feature_test`) using `net/http/httptest` and `blog.NewMemoryStore(...)` with posts of both statuses (include slug `draft-roadmap-2027`) and at least two categories. Cover at least:
   - the index lists published posts and **does not** leak a draft;
   - `/posts/draft-roadmap-2027` and an unknown slug return **404**, a published slug returns 200;
   - `/?category=<slug>` lists only that category and still hides drafts;
   - escaping: a post titled `<script>alert(1)</script>` must appear as `&lt;script&gt;` in the HTML.
2. Create the executable POSIX `starter/ci-smoke.sh` (starts with `#!/bin/sh`):
   - fail if `entity/blog.entity.json`, `internal/web/blog.go`, the views, migration, seeder or the test are missing;
   - assert `urn:smarty-cab:entity:3` in the entity and `"html/template"` in `internal/web/blog.go`; fail on any `"text/template"`;
   - **only when Go exists** (`if command -v go >/dev/null 2>&1`) run `go vet ./...` and `go test ./...`; otherwise print a skip notice;
   - print `Smoke check OK` and exit `0`.
   ```sh
   chmod +x starter/ci-smoke.sh
   sh starter/ci-smoke.sh
   ```
3. Wire `sh starter/ci-smoke.sh` into an active CI workflow (`.github/workflows/verify.yml`, `.sourcecraft/ci.yaml`, `.gitlab-ci.yml`, `.gitea/workflows/verify.yml` or `.gitverse/workflows/verify.yaml`) as an extra step after `sh verify/run.sh`.
4. Commit:
   ```sh
   git add tests starter/ci-smoke.sh .github/workflows/verify.yml
   git commit -m "test(blog): add feature tests, smoke script and CI wiring"
   ```

## Acceptance Criteria
- `tests/feature/blog_test.go` has >= 3 `Test*` functions covering list, draft 404, category filter and escaping.
- `starter/ci-smoke.sh` is executable, POSIX, Go-optional and exits `0`.
- A CI workflow YAML runs `starter/ci-smoke.sh`.
- With Go >= 1.22 installed, `go test ./tests/...` passes at least 3 tests.

## Verify
```sh
sh verify/run.sh
```
