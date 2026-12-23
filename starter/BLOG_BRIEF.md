# Blog Brief — Laravel Go Starter Website Blog

Build a small public blog the way a real Laravel Go + Entity v3 project is built:
**Entity v3 model -> SQL migration + seeder -> SSR `html/template` routes -> tests + CI**.

## Stack contract

| Layer | Rule |
| --- | --- |
| Data | `entity/blog.entity.json` (`"$schema": "urn:smarty-cab:entity:3"`) is the single source of truth. Wire names are camelCase (`publishedAt`); SQL columns are their snake_case projection (`published_at`). |
| SQL | Portable DDL that runs unchanged on SQLite and PostgreSQL (TEXT ids, no AUTOINCREMENT/SERIAL). |
| Web | Go `net/http` + `html/template` only. Never `text/template`, never `template.HTML(...)` on data. |
| UI | UI8Kit utility classes, 8+4 grid (`grid grid-cols-12`, `col-span-8` + `col-span-4`), semantic landmarks. |
| Deps | The module is stdlib-only, so `go test ./...` works offline on any runner. |

## What the skeleton gives you

- `internal/blog` — `Post`, `Category`, `Author`, `Filter`, the `Store` interface and `MemoryStore`.
- `database/migrations` and `database/seeders` — registries (`register(...)`) plus an `Exec` type that has the
  same signature as `go.laravel.com/db.Exec`.
- `resources` — `ViewsFS` embeds `resources/views/**`.
- `starter/blog.entity.skeleton.json` — a valid Entity v3 document with the `categories` collection done for you.

## Data model (Step 01)

Collections (all `"idStrategy": "ulid"`, `"timestamps": true`):

- `categories`: `slug` (required, unique), `name`, `description`, `sortOrder`.
- `authors`: `slug` (required, unique), `name`, `bio`.
- `posts`: `slug` (required, unique), `title`, `excerpt`, `body` (required), `status` (enum `draft`/`published`,
  default `draft`), `publishedAt` (nullable datetime), `category` (belongsTo `categories`, FK `categoryId`, nullable,
  `onDelete: setNull`), `author` (belongsTo `authors`, FK `authorId`, `onDelete: restrict`).

Entity v3 rule: a field cannot be both `required` and have a `default`.

## Seed data (Step 02)

Use these exact slugs and write `"published"` / `"draft"` as string literals:

| Table | slug | status |
| --- | --- | --- |
| categories | `engineering` | — |
| categories | `product` | — |
| authors | `godudy` | — |
| posts | `hello-laravel-go` | `"published"` |
| posts | `entity-v3-single-source-of-truth` | `"published"` |
| posts | `ssr-html-template-safety` | `"published"` |
| posts | `draft-roadmap-2027` | `"draft"` |

## Web contract (Step 03)

```go
func NewBlog(store blog.Store) (*Blog, error)   // parses views with html/template
func (b *Blog) Routes() http.Handler            // GET /{$}  and  GET /posts/{slug}
```

- `GET /` lists published posts; `?category=<slug>` filters; drafts never appear.
- `GET /posts/{slug}` renders the post; drafts and unknown slugs answer **404**.
- Views: `resources/views/layouts/base.html` (`{{block "content" .}}`), pages define `{{define "content"}}`.

### Mapping to a full Laravel Go app

The handlers are plain `net/http`, so they run anywhere. Inside a Laravel Go app (`go.laravel.com`) you mount the same
logic through the router:

```go
r.Get("/posts/{slug}", func(req *web.Request) *web.Response {
    // look up req.PathValue("slug"), render with html/template into a buffer, then:
    return web.Text(html).WithHeader("Content-Type", "text/html; charset=utf-8").WithStatus(http.StatusOK)
})
```

Reference implementation of the full starter: <https://github.com/fastygo/laravel-starter>.
