# Whistle docs

The website for Whistle: https://nel349.github.io/whistle-docs/

Built with [Astro Starlight](https://starlight.astro.build). Pages are in `src/content/docs/`. A push to `main` builds and publishes the site through GitHub Pages.

The laptop setup files served by the site (`public/install.sh`, `public/setup/`) are copied from the whistle repo's committed `setup/` folder by `scripts/sync-setup.sh`, with their checksums. Never edit them here; change them in whistle, commit, and sync.

```sh
npm install
npm run dev          # http://localhost:4321/whistle-docs/
scripts/sync-setup.sh
npm run build
```
