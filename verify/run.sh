#!/bin/sh
# GitCourse oracle for "Laravel Go Starter Website Blog".
# Pure POSIX sh + git. If Go >= 1.22 is installed, extra compile/test checks run.
set -u

PASS_COUNT=0
TOTAL_STEPS=5
NEXT_STEP=""

record_pass() {
  PASS_COUNT=$((PASS_COUNT + 1))
  printf '[PASS] Step %s: %s\n' "$1" "$2"
}

record_fail() {
  if [ -z "$NEXT_STEP" ]; then
    NEXT_STEP="$3"
  fi
  printf '[FAIL] Step %s: %s -- %s\n' "$1" "$2" "$4"
}

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  printf 'ERROR: verify/run.sh must be executed inside a git repository.\n' >&2
  exit 1
fi

REPO_ROOT="$(git rev-parse --show-toplevel)"
cd "$REPO_ROOT" || exit 1

# --- helpers ---------------------------------------------------------------
# has FILE ERE        -> file contains a match
has() { grep -Eq -- "$2" "$1" 2>/dev/null; }
# count FILE ERE      -> number of matches (occurrences, not lines)
count() { grep -Eo -- "$2" "$1" 2>/dev/null | wc -l | tr -d ' '; }
# committed FILE...   -> prints the first file that is not committed or has local edits
not_committed() {
  for f in "$@"; do
    if ! git ls-files --error-unmatch -- "$f" >/dev/null 2>&1; then
      printf '%s' "$f (not committed: run git add + git commit)"
      return 0
    fi
    if ! git diff --quiet HEAD -- "$f" 2>/dev/null; then
      printf '%s' "$f (has uncommitted changes)"
      return 0
    fi
  done
  return 1
}
# first 7-char SHA of the commit that added FILE
added_sha() { git log --all --diff-filter=A --format='%h' --abbrev=7 -- "$1" 2>/dev/null | tail -n 1; }

GO_OK=0
if command -v go >/dev/null 2>&1; then
  GOV="$(go env GOVERSION 2>/dev/null | sed 's/^go//')"
  case "$GOV" in
    1.2[2-9]*|1.[3-9][0-9]*|[2-9].*) GO_OK=1 ;;
  esac
fi

ENTITY="entity/blog.entity.json"
MIG="database/migrations/2026_01_01_000001_create_blog_tables.go"
SEED="database/seeders/blog_seeder.go"
HANDLER="internal/web/blog.go"
BASE="resources/views/layouts/base.html"
INDEX="resources/views/pages/index.html"
POST="resources/views/pages/post.html"
BLOGTEST="tests/feature/blog_test.go"
SMOKE="starter/ci-smoke.sh"
SKILL="output/SKILL.md"

PYCHECK='import json, sys
try:
    m = json.load(open(sys.argv[1]))
except Exception as e:
    print("invalid JSON: %s" % e); sys.exit(1)
cols = {c.get("name"): c for c in m.get("collections", [])}
for n in ("categories", "authors", "posts"):
    if n not in cols:
        print("missing collection " + n); sys.exit(1)
    f = {x.get("name"): x for x in cols[n].get("fields", [])}
    s = f.get("slug")
    if not s or not s.get("unique") or s.get("type") != "string" or not s.get("required"):
        print(n + ".slug must be a required, unique string"); sys.exit(1)
p = {x.get("name"): x for x in cols["posts"]["fields"]}
st = p.get("status")
if not st or st.get("type") != "enum" or sorted(o.get("value") for o in st.get("options", [])) != ["draft", "published"]:
    print("posts.status must be enum [draft, published]"); sys.exit(1)
for rel, fk, tgt in (("category", "categoryId", "categories"), ("author", "authorId", "authors")):
    r = p.get(rel)
    if not r or r.get("type") != "belongsTo" or r.get("foreignKey") != fk or r.get("target") != tgt:
        print("posts.%s must be belongsTo %s via %s" % (rel, tgt, fk)); sys.exit(1)
if "publishedAt" not in p or p["publishedAt"].get("type") not in ("datetime", "timestamp", "string"):
    print("posts.publishedAt must be a datetime"); sys.exit(1)
for c in cols.values():
    for x in c.get("fields", []):
        if x.get("required") and "default" in x:
            print("%s.%s: required and default are mutually exclusive in Entity v3" % (c["name"], x["name"])); sys.exit(1)
'

# ------------------------------------------------------------------
# Step 01: Entity v3 Blog Data Model
# ------------------------------------------------------------------
S1_ERR=""
if [ ! -f "$ENTITY" ]; then
  S1_ERR="$ENTITY not found (start from starter/blog.entity.skeleton.json)"
elif ! has "$ENTITY" '"\$?schema"[[:space:]]*:[[:space:]]*"urn:smarty-cab:entity:3"'; then
  S1_ERR="$ENTITY must declare \"\$schema\": \"urn:smarty-cab:entity:3\""
elif ! has "$ENTITY" '"version"[[:space:]]*:[[:space:]]*3([^0-9]|$)'; then
  S1_ERR="$ENTITY must declare \"version\": 3"
elif ! has "$ENTITY" '"name"[[:space:]]*:[[:space:]]*"categories"' \
  || ! has "$ENTITY" '"name"[[:space:]]*:[[:space:]]*"authors"' \
  || ! has "$ENTITY" '"name"[[:space:]]*:[[:space:]]*"posts"'; then
  S1_ERR="$ENTITY must define collections: categories, authors, posts"
elif [ "$(count "$ENTITY" '"unique"[[:space:]]*:[[:space:]]*true')" -lt 3 ]; then
  S1_ERR="each collection needs a unique slug field (expected 3x \"unique\": true)"
elif [ "$(count "$ENTITY" '"timestamps"[[:space:]]*:[[:space:]]*true')" -lt 3 ]; then
  S1_ERR="each collection needs \"timestamps\": true"
elif [ "$(count "$ENTITY" '"idStrategy"[[:space:]]*:[[:space:]]*"ulid"')" -lt 3 ]; then
  S1_ERR="each collection needs \"idStrategy\": \"ulid\""
elif ! has "$ENTITY" '"name"[[:space:]]*:[[:space:]]*"slug"' \
  || ! has "$ENTITY" '"name"[[:space:]]*:[[:space:]]*"title"' \
  || ! has "$ENTITY" '"name"[[:space:]]*:[[:space:]]*"body"' \
  || ! has "$ENTITY" '"name"[[:space:]]*:[[:space:]]*"status"' \
  || ! has "$ENTITY" '"name"[[:space:]]*:[[:space:]]*"publishedAt"'; then
  S1_ERR="posts need wire-named fields: slug, title, body, status, publishedAt (camelCase)"
elif ! has "$ENTITY" '"value"[[:space:]]*:[[:space:]]*"draft"' || ! has "$ENTITY" '"value"[[:space:]]*:[[:space:]]*"published"'; then
  S1_ERR="posts.status must be an enum with options draft and published"
elif ! has "$ENTITY" '"belongsTo"' \
  || ! has "$ENTITY" '"foreignKey"[[:space:]]*:[[:space:]]*"categoryId"' \
  || ! has "$ENTITY" '"foreignKey"[[:space:]]*:[[:space:]]*"authorId"' \
  || ! has "$ENTITY" '"target"[[:space:]]*:[[:space:]]*"categories"' \
  || ! has "$ENTITY" '"target"[[:space:]]*:[[:space:]]*"authors"'; then
  S1_ERR="posts need belongsTo relations: category (categoryId -> categories) and author (authorId -> authors)"
else
  if command -v python3 >/dev/null 2>&1; then
    PYOUT="$(python3 -c "$PYCHECK" "$ENTITY" 2>&1)" || S1_ERR="$ENTITY: $PYOUT"
  fi
  if [ -z "$S1_ERR" ]; then
    if NC="$(not_committed "$ENTITY")"; then
      S1_ERR="$NC"
    elif ! git log --all --format='%s' -- "$ENTITY" | grep -Eq '^(feat|fix|refactor|chore|docs|build)(\([^)]+\))?!?: .+'; then
      S1_ERR="the commit that adds $ENTITY must use a Conventional Commit subject, e.g. feat(entity): add blog data model"
    fi
  fi
fi

if [ -z "$S1_ERR" ]; then
  record_pass "01" "Entity v3 Blog Data Model"
else
  record_fail "01" "Entity v3 Blog Data Model" "steps/01-entity-data-model.md" "$S1_ERR"
fi

# ------------------------------------------------------------------
# Step 02: SQL Migration & Idempotent Seeder
# ------------------------------------------------------------------
S2_ERR=""
if [ ! -f "$MIG" ]; then
  S2_ERR="$MIG not found"
elif [ ! -f "$SEED" ]; then
  S2_ERR="$SEED not found"
elif ! has "$MIG" '^package migrations$'; then
  S2_ERR="$MIG must be in package migrations"
elif ! has "$MIG" 'register\([[:space:]]*"2026_01_01_000001_create_blog_tables"'; then
  S2_ERR="$MIG must call register(\"2026_01_01_000001_create_blog_tables\", ...) in init()"
elif ! has "$MIG" 'CREATE TABLE[[:space:]]+(IF NOT EXISTS[[:space:]]+)?"?categories"?' \
  || ! has "$MIG" 'CREATE TABLE[[:space:]]+(IF NOT EXISTS[[:space:]]+)?"?authors"?' \
  || ! has "$MIG" 'CREATE TABLE[[:space:]]+(IF NOT EXISTS[[:space:]]+)?"?posts"?'; then
  S2_ERR="$MIG must CREATE TABLE categories, authors and posts"
elif [ "$(count "$MIG" 'UNIQUE')" -lt 3 ]; then
  S2_ERR="$MIG: slug must be UNIQUE in all three tables"
elif [ "$(count "$MIG" 'REFERENCES|FOREIGN KEY')" -lt 2 ]; then
  S2_ERR="$MIG: posts needs two foreign keys (category_id -> categories, author_id -> authors)"
elif ! has "$MIG" 'CREATE (UNIQUE )?INDEX'; then
  S2_ERR="$MIG: add at least one index (e.g. posts status + published_at)"
elif ! has "$MIG" '"?category_id"?' || ! has "$MIG" '"?author_id"?' || ! has "$MIG" '"?published_at"?' \
  || ! has "$MIG" 'created_at' || ! has "$MIG" 'updated_at'; then
  S2_ERR="$MIG: columns must be the snake_case projection of the entity wire names (category_id, author_id, published_at, created_at, updated_at)"
elif ! has "$MIG" "CHECK[[:space:]]*\(.*status.*IN[[:space:]]*\(.*draft.*published"; then
  S2_ERR="$MIG: posts.status needs CHECK (\"status\" IN ('draft', 'published'))"
elif has "$MIG" 'AUTOINCREMENT|SERIAL|AUTO_INCREMENT|ENGINE=|PRAGMA'; then
  S2_ERR="$MIG must stay portable (no AUTOINCREMENT/SERIAL/AUTO_INCREMENT/ENGINE=/PRAGMA): it runs on SQLite and PostgreSQL"
elif ! has "$SEED" '^package seeders$'; then
  S2_ERR="$SEED must be in package seeders"
elif ! has "$SEED" 'register\('; then
  S2_ERR="$SEED must register its seeder with register(...) in init()"
elif ! has "$SEED" 'ON CONFLICT|INSERT OR IGNORE|NOT EXISTS'; then
  S2_ERR="$SEED must be idempotent: use ON CONFLICT (slug) DO NOTHING (or INSERT OR IGNORE / WHERE NOT EXISTS)"
elif has "$SEED" 'DELETE FROM|DROP TABLE|TRUNCATE'; then
  S2_ERR="$SEED must not delete data: idempotent means safe to re-run, not wipe-and-reload"
elif ! has "$SEED" '"engineering"' || ! has "$SEED" '"product"' || ! has "$SEED" '"godudy"'; then
  S2_ERR="$SEED must seed categories engineering + product and author godudy (see starter/BLOG_BRIEF.md)"
elif ! has "$SEED" '"hello-laravel-go"' || ! has "$SEED" '"entity-v3-single-source-of-truth"' \
  || ! has "$SEED" '"ssr-html-template-safety"' || ! has "$SEED" '"draft-roadmap-2027"'; then
  S2_ERR="$SEED must seed the 4 posts listed in starter/BLOG_BRIEF.md"
elif [ "$(count "$SEED" '"published"')" -lt 3 ] || [ "$(count "$SEED" '"draft"')" -lt 1 ]; then
  S2_ERR="$SEED must seed 3 posts with status \"published\" and 1 with status \"draft\" (string literals)"
elif NC="$(not_committed "$MIG" "$SEED")"; then
  S2_ERR="$NC"
elif [ "$GO_OK" -eq 1 ] && ! go vet ./database/... >/tmp/gc-blog-vet.$$ 2>&1; then
  S2_ERR="go vet ./database/... failed: $(head -n 3 /tmp/gc-blog-vet.$$ | tr '\n' ' ')"
fi
rm -f /tmp/gc-blog-vet.$$ 2>/dev/null

if [ -z "$S2_ERR" ]; then
  record_pass "02" "SQL Migration & Idempotent Seeder"
else
  record_fail "02" "SQL Migration & Idempotent Seeder" "steps/02-migration-and-seeder.md" "$S2_ERR"
fi

# ------------------------------------------------------------------
# Step 03: SSR html/template Blog Routes & Views
# ------------------------------------------------------------------
S3_ERR=""
if [ ! -f "$HANDLER" ]; then
  S3_ERR="$HANDLER not found"
elif [ ! -f "$BASE" ] || [ ! -f "$INDEX" ] || [ ! -f "$POST" ]; then
  S3_ERR="views missing: need $BASE, $INDEX and $POST"
elif ! has "$HANDLER" '^package web$'; then
  S3_ERR="$HANDLER must be in package web"
elif ! has "$HANDLER" '"html/template"'; then
  S3_ERR="$HANDLER must import \"html/template\" (auto-escaping SSR)"
elif grep -rEq '"text/template"' --include='*.go' . 2>/dev/null; then
  S3_ERR="text/template is forbidden anywhere in the module: it does not escape HTML"
elif grep -rEq 'template\.(HTML|JS|JSStr|CSS|URL|HTMLAttr)\(' --include='*.go' . 2>/dev/null; then
  S3_ERR="never wrap values in template.HTML/JS/URL/...: it disables escaping (XSS)"
elif grep -rEq '\|[[:space:]]*(safe|safeHTML|raw|unescape)\b' resources/views 2>/dev/null; then
  S3_ERR="views must not use unsafe pipelines (safe/safeHTML/raw)"
elif ! has "$HANDLER" 'func NewBlog\(' || ! has "$HANDLER" 'Routes\(\)'; then
  S3_ERR="$HANDLER must expose NewBlog(store blog.Store) (*Blog, error) and (*Blog).Routes() http.Handler"
elif ! has "$HANDLER" '"GET /\{\$\}"|"GET /"|"/"' || ! has "$HANDLER" '/posts/\{slug\}'; then
  S3_ERR="$HANDLER must route GET / and GET /posts/{slug}"
elif ! has "$HANDLER" 'PathValue\("slug"\)'; then
  S3_ERR="$HANDLER must read the slug with r.PathValue(\"slug\")"
elif ! has "$HANDLER" 'Query\(\)\.Get\("category"\)'; then
  S3_ERR="$HANDLER must support the ?category=<slug> filter via r.URL.Query().Get(\"category\")"
elif ! has "$HANDLER" 'PublishedOnly:[[:space:]]*true' && ! has "$HANDLER" 'StatusPublished|"published"'; then
  S3_ERR="$HANDLER must hide drafts (blog.Filter{PublishedOnly: true} and a StatusPublished check)"
elif ! has "$HANDLER" 'StatusNotFound|http\.NotFound'; then
  S3_ERR="$HANDLER must return 404 (http.NotFound) for drafts and unknown slugs"
elif ! has "$BASE" '(<!doctype html>|<!DOCTYPE html>)' || ! has "$BASE" '<html[^>]*lang='; then
  S3_ERR="$BASE needs <!doctype html> and <html lang=...>"
elif ! has "$BASE" '<header' || ! has "$BASE" '<main' || ! has "$BASE" '<footer' || ! has "$BASE" '<nav'; then
  S3_ERR="$BASE needs semantic landmarks: <header>, <nav>, <main>, <footer>"
elif ! has "$BASE" '\{\{[[:space:]]*(block|template)[[:space:]]+"content"'; then
  S3_ERR="$BASE must render page bodies with {{block \"content\" .}} (or {{template \"content\" .}})"
elif ! has "$INDEX" '\{\{[[:space:]]*define[[:space:]]+"content"' || ! has "$POST" '\{\{[[:space:]]*define[[:space:]]+"content"'; then
  S3_ERR="pages must {{define \"content\"}} so they plug into the base layout"
elif ! has "$INDEX" '\{\{[[:space:]]*range' || ! has "$INDEX" '<article' || ! has "$INDEX" '\?category='; then
  S3_ERR="$INDEX needs {{range}} over posts, <article> cards and ?category= filter links"
elif ! has "$POST" '<article' || ! has "$POST" '<h1' || ! has "$POST" '\{\{[[:space:]]*\.Post\.Title'; then
  S3_ERR="$POST needs <article>, <h1> and {{.Post.Title}}"
elif [ "$(cat "$BASE" "$INDEX" "$POST" | grep -Eo 'class="[^"]+"' | wc -l | tr -d ' ')" -lt 8 ]; then
  S3_ERR="views need UI8Kit utility classes (expected at least 8 class=\"...\" attributes, e.g. grid grid-cols-12 / col-span-8 / col-span-4)"
elif NC="$(not_committed "$HANDLER" "$BASE" "$INDEX" "$POST")"; then
  S3_ERR="$NC"
elif [ "$GO_OK" -eq 1 ] && ! go build ./... >/tmp/gc-blog-build.$$ 2>&1; then
  S3_ERR="go build ./... failed: $(head -n 3 /tmp/gc-blog-build.$$ | tr '\n' ' ')"
fi
rm -f /tmp/gc-blog-build.$$ 2>/dev/null

if [ -z "$S3_ERR" ]; then
  record_pass "03" "SSR html/template Blog Routes & Views"
else
  record_fail "03" "SSR html/template Blog Routes & Views" "steps/03-ssr-routes-and-views.md" "$S3_ERR"
fi

# ------------------------------------------------------------------
# Step 04: Feature Tests, Smoke Script & Cross-Platform CI
# ------------------------------------------------------------------
S4_ERR=""
if [ ! -f "$BLOGTEST" ]; then
  S4_ERR="$BLOGTEST not found"
elif ! has "$BLOGTEST" '^package feature_test$'; then
  S4_ERR="$BLOGTEST must be in package feature_test"
elif [ "$(count "$BLOGTEST" '^func Test[A-Za-z0-9_]+\(t \*testing\.T\)')" -lt 3 ]; then
  S4_ERR="$BLOGTEST needs at least 3 Test functions (published list, draft 404, category filter)"
elif ! has "$BLOGTEST" 'httptest\.' || ! has "$BLOGTEST" 'NewBlog\('; then
  S4_ERR="$BLOGTEST must drive web.NewBlog(...).Routes() through net/http/httptest"
elif ! has "$BLOGTEST" 'draft-roadmap-2027' || ! has "$BLOGTEST" 'StatusNotFound|404'; then
  S4_ERR="$BLOGTEST must assert that /posts/draft-roadmap-2027 returns 404"
elif ! has "$BLOGTEST" '\?category=[a-z]+'; then
  S4_ERR="$BLOGTEST must exercise the ?category=<slug> filter"
elif ! has "$BLOGTEST" '&lt;'; then
  S4_ERR="$BLOGTEST must prove html/template escaping (assert an escaped &lt; sequence for a <script> title)"
elif [ ! -f "$SMOKE" ]; then
  S4_ERR="$SMOKE not found"
elif [ ! -x "$SMOKE" ]; then
  S4_ERR="$SMOKE must be executable (chmod +x $SMOKE; git add commits the mode)"
elif ! head -n 1 "$SMOKE" | grep -q '^#!/bin/sh'; then
  S4_ERR="$SMOKE must start with '#!/bin/sh'"
elif ! has "$SMOKE" 'blog\.entity\.json' || ! has "$SMOKE" 'internal/web/blog\.go'; then
  S4_ERR="$SMOKE must check entity/blog.entity.json and internal/web/blog.go"
elif ! has "$SMOKE" 'command -v go' || ! has "$SMOKE" 'go test'; then
  S4_ERR="$SMOKE must run 'go test ./...' only when Go is installed (guard with: command -v go)"
elif ! sh "$SMOKE" >/tmp/gc-blog-smoke.$$ 2>&1; then
  S4_ERR="sh $SMOKE failed: $(tail -n 3 /tmp/gc-blog-smoke.$$ | tr '\n' ' ')"
else
  CI_WIRED=0
  for wf in .github/workflows/verify.yml .gitverse/workflows/verify.yaml .sourcecraft/ci.yaml .gitlab-ci.yml .gitea/workflows/verify.yml; do
    if [ -f "$wf" ] && grep -q 'starter/ci-smoke\.sh' "$wf"; then
      CI_WIRED=1
      break
    fi
  done
  if [ "$CI_WIRED" -ne 1 ]; then
    S4_ERR="an active CI workflow YAML must run 'sh starter/ci-smoke.sh'"
  elif NC="$(not_committed "$BLOGTEST" "$SMOKE")"; then
    S4_ERR="$NC"
  elif [ "$GO_OK" -eq 1 ]; then
    PASSED="$(go test -v ./tests/... 2>&1 | grep -c '^--- PASS')"
    if [ "$PASSED" -lt 3 ]; then
      S4_ERR="go test ./tests/... must pass at least 3 tests (found $PASSED)"
    fi
  fi
fi
rm -f /tmp/gc-blog-smoke.$$ 2>/dev/null

if [ -z "$S4_ERR" ]; then
  record_pass "04" "Feature Tests, Smoke Script & Cross-Platform CI"
else
  record_fail "04" "Feature Tests, Smoke Script & Cross-Platform CI" "steps/04-tests-and-ci.md" "$S4_ERR"
fi

# ------------------------------------------------------------------
# Step 05: Verified Competency Artifact
# ------------------------------------------------------------------
S5_ERR=""
if [ ! -f "$SKILL" ]; then
  S5_ERR="$SKILL not found"
elif ! has "$SKILL" '^# Laravel Go Blog Competency'; then
  S5_ERR="$SKILL missing heading '# Laravel Go Blog Competency'"
elif ! has "$SKILL" '^## Verified Architecture'; then
  S5_ERR="$SKILL missing heading '## Verified Architecture'"
elif ! has "$SKILL" '^## Security Checklist'; then
  S5_ERR="$SKILL missing heading '## Security Checklist'"
elif ! has "$SKILL" '^## 12-Factor Notes'; then
  S5_ERR="$SKILL missing heading '## 12-Factor Notes'"
elif ! has "$SKILL" '^## Completion Evidence'; then
  S5_ERR="$SKILL missing heading '## Completion Evidence'"
elif ! has "$SKILL" 'urn:smarty-cab:entity:3' || ! has "$SKILL" 'html/template' || ! has "$SKILL" 'draft'; then
  S5_ERR="$SKILL must mention urn:smarty-cab:entity:3, html/template and draft isolation"
elif ! has "$SKILL" 'entity/blog\.entity\.json' || ! has "$SKILL" 'internal/web/blog\.go' || ! has "$SKILL" 'tests/feature/blog_test\.go'; then
  S5_ERR="$SKILL must cite entity/blog.entity.json, internal/web/blog.go and tests/feature/blog_test.go"
elif [ "$(count "$SKILL" '^- \[x\]')" -lt 5 ]; then
  S5_ERR="$SKILL needs at least 5 checked items ('- [x] ...') in the Security Checklist"
elif NC="$(not_committed "$SKILL")"; then
  S5_ERR="$NC"
else
  EVIDENCE_OK=0
  for f in "$ENTITY" "$HANDLER" "$BLOGTEST"; do
    sha="$(added_sha "$f")"
    if [ -n "$sha" ] && grep -q "$sha" "$SKILL"; then
      EVIDENCE_OK=1
      break
    fi
  done
  if [ "$EVIDENCE_OK" -ne 1 ]; then
    S5_ERR="$SKILL must include the real 7-char SHA of the commit that added entity/blog.entity.json, internal/web/blog.go or tests/feature/blog_test.go (git log --diff-filter=A --format=%h -- <file>)"
  fi
fi

if [ -z "$S5_ERR" ]; then
  record_pass "05" "Verified Competency Artifact (output/SKILL.md)"
else
  record_fail "05" "Verified Competency Artifact (output/SKILL.md)" "steps/05-competency-skill.md" "$S5_ERR"
fi

# ------------------------------------------------------------------
# Summary
# ------------------------------------------------------------------
printf '\n'
if [ "$PASS_COUNT" -eq "$TOTAL_STEPS" ]; then
  printf '%d/%d PASSED — COURSE COMPLETED\n' "$PASS_COUNT" "$TOTAL_STEPS"
  exit 0
else
  printf '%d/%d PASSED — Next step: %s\n' "$PASS_COUNT" "$TOTAL_STEPS" "$NEXT_STEP"
  exit 1
fi
