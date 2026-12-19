# Get a page ready before it goes live

A shared page is often the first thing a receiver sees from the person, usually on a phone, in two
seconds. Before calling `share` with HTML, check and fix these. Fix them, say in one line what you
fixed, and ask only what the person needs to decide.

## Checklist

1. **Title.** A real `<title>` that says what it is ("Acme proposal · Maya Rao"), not "Document".
   No round or version labels ("v3", "v2.1", "draft", "final") in `<title>`, `og:title` or the
   share `title`: visitors see them in the tab and in link previews. WarpCloud numbers versions
   itself; the next round is `update` on the same link.
2. **Description.** `<meta name="description" content="…">`, one sentence. Use the same sentence as
   the share `description`.
3. **Social preview.** Open Graph tags so the link unfurls well in Slack, WhatsApp, iMessage and X:
   `og:title`, `og:description`, and `og:image` when there is a fitting image (1200×630).
4. **Mobile.** `<meta name="viewport" content="width=device-width, initial-scale=1">`. No fixed widths
   wider than 360px. Text at least 16px. Tap targets at least 44px.
5. **Favicon.** A small inline SVG favicon (`<link rel="icon" href="data:image/svg+xml,…">`) is enough.
6. **Self-contained.** Single-file pages must not depend on local files. Inline small images as data
   URIs or SVG; use absolute `https://` URLs for anything hosted elsewhere.
7. **No secrets, no placeholders.** No API keys, no "Lorem ipsum", no "TODO", no broken links, no `localhost` addresses.
8. **Readable without scripts.** Key content should render even if JavaScript is slow.
9. **Light by default.** Use a light theme unless the person asked for dark; respect
   `prefers-color-scheme` if you support both.
10. **Designed, not default.** A real direction (colors, display font, art, motion), per
   `references/app-design.md`. A gray page with a white card is not ready.

## Then share

Call `share` with `content` set to the HTML, `filename: "index.html"`, a `title`, the `description`,
and `for` from what the person said (see `references/share.md`).
