# Pedro Sanchez — Portfolio

A personal portfolio website built with Flutter Web. All content (bio,
contact, experience timeline, projects) comes from one YAML file kept outside
this repo, and the site is deployed to Cloudflare Pages via GitHub Actions.

Live at [pedrosanchez.dev](https://pedrosanchez.dev).

## Tech stack

- **Flutter (Dart)** — compiled to web via `flutter build web`
- **One content file** (`content/content.yaml`) — everything about you, bundled into the build
- **Provider** — app-level state management
- **Google Fonts** / **Font Awesome** — typography and icons
- **url_launcher** — mailto/tel/external links
- **GitHub Actions → Cloudflare Pages** — CI/CD

## Project structure

```
lib/
  main.dart                 App entry point, theming, responsive layout, scroll navigation
  site_config.dart           Generic template config: theme colors, font, mobile breakpoint
  content.dart                Loads content/content.yaml at startup (SiteContent)
  models/                     TimelineEvent, PortfolioItem
  widgets/                     All UI components (see below)

functions/
  _middleware.js             Cloudflare Pages Function: redirects the *.pages.dev
                              domain to the custom domain

web/
  index.html, manifest.json  Browser tab title, PWA name/description, link-preview tags.
                              Contain placeholders (see "Configuration" below)
  robots.txt, sitemap.xml    Crawler rules and sitemap. Like index.html, they contain
                              __SITE_URL__ / __SITE_DESCRIPTION__ placeholders

tool/
  personalize_web.py         Fills the web/ placeholders in build/web and makes the
                              favicon, PWA icons and og-image.png from your portrait

content.example.yaml         The content format, with example values
content/                     Gitignored. content.yaml + portrait.jpg (your private content repo)
assets/images/portrait.jpg   Gitignored. Copied from content/portrait.jpg

.github/workflows/deploy.yml  Build + deploy pipeline (see "Deployment" below)
```

### Widgets

| Widget | Purpose |
|---|---|
| `hero_header.dart` | Portrait, name, tagline |
| `about_me.dart` | Bio paragraph |
| `timeline.dart` / `event_detail_page.dart` | Experience timeline and its detail view |
| `portfolio.dart` / `project_detail_page.dart` | Portfolio grid and its detail view |
| `navigation_bar.dart` / `mobile_drawer.dart` | Desktop top nav / mobile hamburger drawer |
| `social_media_rail.dart` / `social_media_icons.dart` | GitHub/LinkedIn/email/phone links (desktop rail vs. mobile row) |
| `footer.dart` | Copyright + Impressum/Datenschutz links |
| `legal_page.dart` | Combined Impressum & Datenschutzerklärung page |

## Configuration: code here, content elsewhere

The repo can be forked without carrying anyone else's personal data:

- **`lib/site_config.dart`** — committed. Generic template config: accent
  color, surface colors, font, breakpoints. Nothing here identifies anyone.
- **`content/content.yaml`** — **gitignored**. Everything about a specific
  person: name, tagline, bio, contact links, CV link, Impressum details,
  experience timeline and projects. `content.example.yaml` documents every
  field. Put your portrait next to it as `content/portrait.jpg`.

In this repo's own deployment, `content/` is a separate **private
repository** that `deploy.yml` checks out before building. Editing your
content means editing that one file.

The files in `web/` (browser tab title, PWA name, link-preview tags,
robots.txt, sitemap) contain `__DISPLAY_NAME__`, `__SITE_URL__` and
`__SITE_DESCRIPTION__` placeholders. After the build, `tool/personalize_web.py`
fills them from the `site:` block of `content/content.yaml` and renders the
link-preview image (`og-image.png`), the favicon and the PWA icons from the
portrait. To check it locally, `pip install pillow pyyaml`, copy your
portrait to `assets/images/portrait.jpg`, and after `flutter build web` run:

```
python3 tool/personalize_web.py build/web
```

### ⚠️ Impressum/Datenschutz is Germany-specific

The `legal_page.dart` content (Impressum under § 5 DDG, Datenschutzerklärung
under Art. 13 GDPR) reflects German law, since this site is operated from
Germany. If you fork this and are not subject to German law, check your own
jurisdiction's requirements before reusing that page as-is — legal notice
and privacy disclosure rules vary widely by country.

## Forking this for yourself

1. **Clone and install**
   ```
   git clone <your-fork-url>
   cd website
   flutter pub get
   ```

2. **Content** — copy the example and fill it in:
   ```
   mkdir -p content && cp content.example.yaml content/content.yaml
   ```
   Add your portrait as `content/portrait.jpg` (and copy it to
   `assets/images/portrait.jpg` for local runs).

3. **Theme** (optional) — edit `lib/site_config.dart` for colors/font/breakpoint.

4. **Content repository** — create a private repository holding
   `content.yaml` and `portrait.jpg`, then in this repo set the variable
   `CONTENT_REPO` (`owner/name`) and the secret `CONTENT_REPO_TOKEN` (see
   "Deployment").

5. **Legal page** — review `lib/widgets/legal_page.dart` against your own
   jurisdiction's requirements (see warning above); adjust or remove as
   appropriate.

6. **Run locally**
   ```
   flutter run -d chrome
   ```

## Deployment

`​.github/workflows/deploy.yml` runs on every push to `main`, on the
"Run workflow" button in the Actions tab, and when the content repository
sends a `content-updated` event (see below):

1. Checks out the repo and the content repository (into `content/`)
2. Copies the portrait, analyzes, tests and runs `flutter build web`
3. Runs `tool/personalize_web.py`: fills the `web/` placeholders and
   makes the favicon, PWA icons and link-preview image
4. Copies `functions/` (Cloudflare Pages Functions) into the build output
5. Deploys `build/web` to Cloudflare Pages

### Required settings

| Name | Kind | Used for |
|---|---|---|
| `CONTENT_REPO` | variable | Your private content repository, `owner/name` |
| `CONTENT_REPO_TOKEN` | secret | Fine-grained token with read-only **Contents** access to that repository |
| `CLOUDFLARE_API_TOKEN` | secret | Cloudflare Pages deploy |
| `CLOUDFLARE_ACCOUNT_ID` | secret | Cloudflare Pages deploy |

### Redeploy when the content changes (optional)

Add this workflow to the content repository as
`.github/workflows/redeploy.yml`. It needs a secret `SITE_REPO_TOKEN` there:
a fine-grained token with **Contents: read and write** on this repository
(GitHub requires that for `repository_dispatch`).

```yaml
name: Redeploy site
on:
  push:
    branches: [main]
jobs:
  dispatch:
    runs-on: ubuntu-latest
    steps:
      - run: gh api repos/OWNER/portfolio-website/dispatches -f event_type=content-updated
        env:
          GH_TOKEN: ${{ secrets.SITE_REPO_TOKEN }}
```

Without it, use "Run workflow" in this repo's Actions tab after editing.

If you fork this and deploy elsewhere (Firebase Hosting, Vercel, Netlify,
etc.), swap the last step of `deploy.yml` for your target's deploy action —
everything before it (content checkout + Flutter build)
stays the same.

Also update `functions/_middleware.js` — it hardcodes a custom-domain
redirect (`pedrosanchez.dev` / `portfolio-v2-ega.pages.dev`) that only
makes sense for this deployment.

## Security

See [SECURITY.md](SECURITY.md) for how secrets are handled and how to report a
vulnerability.

## License

The code is released under the [MIT License](LICENSE). The personal content
in the content repository is not covered by it. Replace it with your own.
