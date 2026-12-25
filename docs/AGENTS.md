# docs/AGENTS.md

Website for dora v3 at https://dora-cli.dev. Built with Astro 5 + Tailwind CSS 4, deployed to Cloudflare Workers (`dora-docs`).

**For dora CLI context, architecture, and Blood conventions, see `../AGENTS.md`.**

## Layout

```text
docs/
├── public/
│   ├── install.sh           # POSIX installer (macOS ARM64, Linux x64/ARM64; supports DORA_INSTALL_DIR, DORA_VERSION)
│   ├── llms.txt             # Plain-text reference for LLM agents (mirrored at llm.txt)
│   └── robots.txt, og-image.webp, favicon.*
└── src/
    ├── pages/
    │   ├── index.astro      # Single-page landing site + embedded SKILL.md sheet
    │   └── og-image.astro   # OG image generator
    ├── components/
    │   ├── CommandSwitcher.astro
    │   ├── ImpactChart.astro
    │   └── InstallCard.astro
    ├── layouts/
    │   └── Layout.astro
    └── styles/
        └── global.css
```

## Commands

Run from `docs/`:

```bash
bun run dev      # http://localhost:4321
bun run build    # production build -> dist/
bun run deploy   # deploy to Cloudflare Workers
```

## Keeping agent docs in sync

When changing CLI commands, flags, install steps, or workflow rules, keep these 4 files in sync:

1. `../SKILL.md`
2. `src/pages/index.astro` (`skillMarkdown` constant)
3. `public/llms.txt` (and `public/llm.txt` mirror)
4. `../README.md`
