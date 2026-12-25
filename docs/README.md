# dora docs

Documentation website for [dora-cli.dev](https://dora-cli.dev), built with Astro 5, Tailwind CSS 4, and deployed to Cloudflare Workers.

## Structure

```text
docs/
├── public/                # Static assets, demo GIFs, llm.txt, robots.txt
├── src/
│   ├── components/        # QuickStart.astro, TerminalCarousel.astro
│   ├── layouts/           # Layout.astro
│   └── pages/             # index.astro, docs.astro, commands.astro, og-image.astro
└── package.json
```

## Commands

Run from `docs/`:

```bash
bun install      # Install dependencies
bun run dev      # Start dev server at http://localhost:4321
bun run build    # Build production site into ./dist/
bun run preview  # Preview production build locally
bun run deploy   # Deploy to Cloudflare Workers
```
