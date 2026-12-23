# AGENTS.md — Laravel Go Starter Website Blog

This repository is an executable competency course. Follow this contract to build a Laravel Go + Entity v3 + SSR `html/template` blog and produce a verified `output/SKILL.md` artifact.

## Mission
Complete Steps 01 through 05 in order using real files and real Git commits until `sh verify/run.sh` passes `5/5` with exit code `0`.

## Rules (Strict)
1. **Do not modify `verify/run.sh`** or falsify checks. Every check must pass through genuine code, files and Git history.
2. **Work step-by-step:** read `starter/BLOG_BRIEF.md`, then `steps/01-entity-data-model.md` through `steps/05-competency-skill.md` in order.
3. **Commit after every step** with Conventional Commits (`feat(entity): ...`, `feat(database): ...`, `feat(web): ...`, `test(blog): ...`, `docs(skill): ...`). The verifier reads `git log`.
4. **Entity v3 is the single source of truth.** Never hand-write columns that are not projected from `entity/blog.entity.json`.
5. **Security is not optional:** only `html/template`; never `text/template`; never `template.HTML(...)`/`template.JS(...)`/`template.URL(...)` on data; drafts must never be listed or served.
6. **Stay portable:** the Go module is stdlib-only; shell scripts use `#!/bin/sh` and avoid bash-only features; SQL must run on SQLite and PostgreSQL.

## Local Verification
```sh
sh verify/run.sh
```
- Exit `1`: prints `[PASS]` / `[FAIL]` per step and points to the next step file.
- Exit `0`: prints `5/5 PASSED — COURSE COMPLETED`.
- If Go >= 1.22 is installed the verifier additionally runs `go vet`, `go build` and `go test`; without Go it relies on deterministic file, pattern and Git checks.

## Machine-Readable Manifest
See [`course.json`](course.json) for structured metadata, step list and expected artifacts.

## Deliverable
Commit everything and push to `main` so CI runs green on your Git platform.
