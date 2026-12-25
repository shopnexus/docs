# trace

`trace` keeps the server's code, tests and API spec and the docs in line with `registry/requirements.yaml`, the only place that defines UC, FR, BR, NFR and ADR IDs. Run it from the umbrella repo `shopnexus`, which has the `docs` and `server` submodules:

```sh
make trace                                         # check, then write registry/trace.json and web/public/openapi.json
make trace-rename FROM=UC-DEAL-02 TO=UC-DEAL-07    # rename one ID everywhere
make trace-rename FROM_WAS=1                       # replace every old ID listed under `was`
cd docs/scripts/trace && bun test                  # the tool's own tests
```

`openapi` bundles `server/api/openapi.yaml` and the files it refers to into `web/public/openapi.json` for the Playground page. Schemas, responses and parameters keep their names under `components`. A name that two files share gets its file's name in front (`ChatQuote`, `ShippingQuote`). Files under `paths/` are copied in as they are.

## Errors (exit 1)

- An ID in code, a test, the spec's `x-uc`, Typst or an MDX page that the registry does not have.
- An old ID still in use (one listed under an entry's `was`).
- The ID of a retired entry (`status: retired`), except in the Typst reports.
- A flow its use case does not have, such as `UC-DEAL-02 E12`.
- A flow or step mark (`// E2`, `// 1.`) outside a function that names a use case.
- A registry entry that points to an unknown ID, a duplicate ID, or a text with a comma and no quotes.
- A flow's `error:` that no `apperr.New` in the server has.
- A placeholder (`{catalog.MaxOnSale}`) that cannot be read: the module lacks the name, two packages have it, the env key is missing, or the `|hint` does not fit.

## Warnings

- A `done` use case that no code or no test names.
- An exception flow of a `done` use case without a test.
- An `untraced` or `planned` use case that code already names.
- A BR, NFR or ADR nothing mentions.
- A Typst report that still names a retired ID or flow. The reports follow the site, so fix it when the chapter is rewritten.
- Every `gaps` entry of a use case: a place where the code differs from the spec.

## How code names an ID

The rule is in the Code shape section of `server/AGENTS.md`. In short: a function's doc comment says `// Open is UC-DEAL-02.`; inside it `// 1.` is a step of the main flow, and `// A1` and `// E2` are an alternate and an exception flow; a test says `// UC-DEAL-02 A1, E1, E2.` above `func Test…`.

## Values read from code

The registry never copies a number from the server. It holds a placeholder, `make trace` reads the value and writes it to `trace.json` (`values`), and the site and Typst fill it in when they build. Change the constant in code, run `make trace`, and the docs follow.

| Placeholder | Read from |
|---|---|
| `{catalog.MaxOnSale}` | a constant, variable or function of a package under `server/internal/catalog/`, unexported names too |
| `{deal.OrderWaits.Seller}` | a Go expression that starts with that name |
| `{provider/firebase.freshFor}` | a subdirectory, when two packages of the module have the name |
| `{env.BOOST_PACKAGES\|packages}` | a key of `infra/stack/env/server.env` |

The part after `|` says how to read the value: `MB` (bytes), `%` (a ratio), `M` (millions), `s` or `days` (a count of them), `packages` (the day:price pairs of `BOOST_PACKAGES`). Without it, a `time.Duration` reads as a duration (24 hours, 3 days) and a number in each language's format (1.000 or 1,000). trace reads them with `go test -overlay`: each package gets a temporary test file that prints its values, and nothing is written into the source tree. Retired entries keep their old numbers, since the code is gone.

The registry does not list a use case's endpoints either: `trace.json` (`api`) takes them from the spec's `x-uc`.

`registry/requirements.en.yaml` holds the English text of each entry for the site. trace reads its placeholders from `requirements.yaml`, so both files use the same ones.

`trace.json` records the server's commit, so the site's links point to the right line. Commit the server first, then run `make trace` and commit `trace.json` to docs.
