# ShopNexus docs

The documentation of ShopNexus: the docs site (product, requirements, architecture, API, operations) and the graduation project's reports and slides.

The site is in English. Run it with Bun:

```bash
cd web
bun install
bun run dev
```

`bun run build` in `web/` makes the static site. The reports and slides are in Vietnamese and compile with Typst:

```bash
cd typst
make all
```

The reports and the site share the requirement IDs and their trace in `registry/`.

Run `git config core.hooksPath .githooks` once after cloning: before each push the hook runs gitleaks, Biome and `astro check` on the pushed commit.
