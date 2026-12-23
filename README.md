# Laravel Go Starter Website Blog

Hands-on, Git-platform-agnostic competency course by **GitCourse** for **AI coding agents** and **software engineers**.

Build a real blog on the **Laravel Go + Entity v3 + SSR `html/template`** stack — the same architecture as [fastygo/laravel-starter](https://github.com/fastygo/laravel-starter). Instead of multiple-choice quizzes, every step is verified against **real files, code patterns and Git history** by a single deterministic POSIX oracle (`verify/run.sh`). At the end you produce a verified competency artifact (`output/SKILL.md`) backed by a real commit hash from your own repository.

## Highlights

- **Zero external dependencies:** the oracle needs only POSIX `sh` and `git`. If Go >= 1.22 is installed it also runs `go vet`, `go build` and `go test` (the module is stdlib-only, so no network is needed).
- **Agent-native:** ships with [`AGENTS.md`](AGENTS.md) so any AI coding agent can complete the course autonomously and prove every step.
- **Git-platform-agnostic:** works on **GitHub**, **SourceCraft**, **GitLab**, **Gitea** and locally — same `verify/run.sh`, thin CI adapters.
- **Real engineering tasks:** Entity v3 data modelling (single source of truth), portable SQL migration, idempotent seeder, SSR with Go `html/template`, draft isolation, XSS-safe rendering, feature tests, CI smoke checks and verifiable skill documentation.

## How It Works

1. **Create your own copy** using **Use this template** (or clone/import this repository into your Git platform).
2. **Read** [`starter/BLOG_BRIEF.md`](starter/BLOG_BRIEF.md) — the full specification.
3. **Run the verifier** at any time to see your progress:
   ```sh
   sh verify/run.sh
   ```
4. **Complete Steps 01 through 05** in order, committing after each step.
5. **Push to `main`** and confirm your CI pipeline and local `sh verify/run.sh` both pass `5/5`.

## Quick Start

### For an AI Agent

Give your agent this prompt after creating your repository from the template:

```text
Clone this repository, read AGENTS.md and starter/BLOG_BRIEF.md, and complete Steps 01 through 05 in order.
Commit after each step with a Conventional Commit.
Run `sh verify/run.sh` after each step until it outputs `5/5 PASSED — COURSE COMPLETED` and exits with code 0.
```

### For a Developer

```sh
git clone <your-repo-url>
cd <repo-dir>
sh verify/run.sh
```

## Curriculum

| Step | Topic | Guide | Verified Evidence |
| --- | --- | --- | --- |
| 01 | Entity v3 Blog Data Model | [steps/01-entity-data-model.md](steps/01-entity-data-model.md) | `entity/blog.entity.json` (`urn:smarty-cab:entity:3`): `categories`, `authors`, `posts`, relations, `draft`/`published` enum, Conventional Commit |
| 02 | SQL Migration & Idempotent Seeder | [steps/02-migration-and-seeder.md](steps/02-migration-and-seeder.md) | Portable DDL with unique slugs, foreign keys, index; `ON CONFLICT DO NOTHING` seeder with 3 published posts + 1 draft |
| 03 | SSR `html/template` Routes & Views | [steps/03-ssr-routes-and-views.md](steps/03-ssr-routes-and-views.md) | `/`, `?category=`, `/posts/{slug}` (404 for drafts), landmarks, UI8Kit classes, no `text/template` / `template.HTML` |
| 04 | Feature Tests, Smoke Script & CI | [steps/04-tests-and-ci.md](steps/04-tests-and-ci.md) | `tests/feature/blog_test.go` (list, draft 404, category filter, escaping) + executable POSIX `starter/ci-smoke.sh` wired into CI |
| 05 | Competency Artifact (`output/SKILL.md`) | [steps/05-competency-skill.md](steps/05-competency-skill.md) | Architecture + security + 12-factor notes citing a real commit SHA |

## Supported Git Platforms

Every platform executes the exact same `sh verify/run.sh` script:

| Platform | CI Adapter |
| --- | --- |
| GitHub Actions | `.github/workflows/verify.yml` |
| SourceCraft CI | `.sourcecraft/ci.yaml` |
| GitLab CI | `.gitlab-ci.yml` |
| Gitea Actions | `.gitea/workflows/verify.yml` |
| Local machine | `sh verify/run.sh` |

## Repository Structure

```text
.
├── AGENTS.md           # Machine-readable instructions for AI coding agents
├── course.json         # Course metadata and step manifest
├── go.mod              # Stdlib-only Go module (offline-friendly)
├── internal/blog/      # Domain structs, Store interface, MemoryStore
├── database/           # migrations/ and seeders/ registries (you add the files)
├── resources/          # Embedded views (you add layouts/ and pages/)
├── starter/            # BLOG_BRIEF.md, Entity skeleton, your ci-smoke.sh
├── steps/              # Step-by-step guides (01 through 05)
├── verify/run.sh       # Pure POSIX verification oracle
└── output/             # Your verified competency artifact (output/SKILL.md)
```

## Completion Criterion

Running `sh verify/run.sh` prints:

```text
5/5 PASSED — COURSE COMPLETED
```

and exits with code `0`, with `output/SKILL.md` committed on `main`.

## License

MIT — see [`LICENSE`](LICENSE).
