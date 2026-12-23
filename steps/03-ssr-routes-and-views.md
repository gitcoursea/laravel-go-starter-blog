# Step 03 — SSR html/template Blog Routes & Views

## Objective
Serve the blog from Go with **server-side rendering** and Go's `html/template`, whose contextual auto-escaping protects you from XSS by default.

## Tasks
1. Write `internal/web/blog.go` (`package web`) with:
   - `type Blog struct` holding a `blog.Store` and parsed templates;
   - `func NewBlog(store blog.Store) (*Blog, error)` — parse the views with `template.ParseFS(resources.ViewsFS, "views/layouts/base.html", "views/pages/index.html")` (and the same for `post.html`);
   - `func (b *Blog) Routes() http.Handler` — a Go 1.22 `http.ServeMux` with `GET /{$}` and `GET /posts/{slug}`;
   - `Index`: read `r.URL.Query().Get("category")`, call `store.ListPosts(ctx, blog.Filter{CategorySlug: ..., PublishedOnly: true})`, never show drafts;
   - `Show`: `r.PathValue("slug")`; answer **404** (`http.NotFound`) for unknown slugs **and drafts**;
   - render into a `bytes.Buffer` first, then write `Content-Type: text/html; charset=utf-8` — so a template error becomes a clean 500, not half a page.
2. Create the views (UI8Kit utility classes, 8+4 grid):
   - `resources/views/layouts/base.html`: `<!doctype html>`, `<html lang>`, `<header>`, `<nav>`, `<main>`, `<footer>`, and `{{block "content" .}}{{end}}`;
   - `resources/views/pages/index.html`: `{{define "content"}}`, a `grid grid-cols-12` layout (`col-span-8` posts + `col-span-4` categories aside), `{{range .Posts}}` of `<article>` cards, and category links `/?category=<slug>`;
   - `resources/views/pages/post.html`: `{{define "content"}}`, `<article>`, `<h1>{{.Post.Title}}</h1>`, the body.
3. Security rules (checked by the verifier): import `"html/template"`; **never** `"text/template"`; **never** `template.HTML(...)`, `template.JS(...)`, `template.URL(...)` or `| safe` pipelines.
4. Commit:
   ```sh
   git add internal/web resources
   git commit -m "feat(web): add SSR blog routes and views"
   ```

## Acceptance Criteria
- Routes `/` and `/posts/{slug}`, category filter, draft filtering and 404 handling are present in `internal/web/blog.go`.
- Strict `html/template` usage; no unsafe escaping bypasses anywhere in the module or views.
- Views contain the semantic landmarks, the `content` block/define wiring, `<article>` and at least 8 UI8Kit `class="..."` attributes.
- Files are committed (and `go build ./...` passes when Go >= 1.22 is installed).

## Verify
```sh
sh verify/run.sh
```
