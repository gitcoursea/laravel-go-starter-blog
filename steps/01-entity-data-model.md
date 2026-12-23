# Step 01 — Entity v3 Blog Data Model

## Objective
Describe the blog once, in `entity/blog.entity.json`, using **Entity v3** (`urn:smarty-cab:entity:3`). In Laravel Go + Entity projects this file is the single source of truth: tables, columns, constraints and API shapes are projected from it.

## Tasks
1. Create the folder and copy the skeleton (it already contains a finished `categories` collection as a worked example):
   ```sh
   mkdir -p entity
   cp starter/blog.entity.skeleton.json entity/blog.entity.json
   ```
2. Add the `authors` and `posts` collections exactly as described in [`starter/BLOG_BRIEF.md`](../starter/BLOG_BRIEF.md): unique `slug`, `status` enum (`draft` / `published`, default `draft`), nullable `publishedAt`, and two `belongsTo` relations (`categoryId` -> `categories`, `authorId` -> `authors`).
3. Respect Entity v3 rules: camelCase wire names, `"idStrategy": "ulid"`, `"timestamps": true`, and **never** combine `required` with `default` on one field.
4. Commit with a Conventional Commit:
   ```sh
   git add entity/blog.entity.json
   git commit -m "feat(entity): add blog data model"
   ```

## Acceptance Criteria
- `entity/blog.entity.json` declares `"$schema": "urn:smarty-cab:entity:3"` and `"version": 3`.
- Collections `categories`, `authors`, `posts`, each with `idStrategy: ulid`, `timestamps: true` and a required unique `slug`.
- `posts.status` is an enum with exactly `draft` and `published`; `posts.publishedAt` exists.
- `posts.category` and `posts.author` are `belongsTo` relations with the right `foreignKey` and `target`.
- The file is committed with a Conventional Commit subject (`feat`, `fix`, `refactor`, `chore`, `docs`, `build`).

## Verify
```sh
sh verify/run.sh
```
