# Make it look designed

Every app, page and form you put on WarpCloud is the person's work in front of their clients,
guests or customers. It should look like a good studio made it for *this* subject, not like a
default. Plain is not safe: a gray page with a white card and a black button reads as unfinished
and forgettable. Aim for vivid, warm and confident, still light and easy to use.

Do this for every new app or page, without being asked. When the person gives a brand (colors,
logo, fonts, photos), use theirs and skip the picking below.

## 1. Pick a direction (one line, before you write CSS)

Name the subject's mood in a few words, then choose one direction and commit to it. Mix nothing.

| Direction | Fits | Page | Accent | Second | Ink | Titles | Text |
|---|---|---|---|---|---|---|---|
| **Sunlit** | studios, food, wellness, small shops | `#fff8ef` | `#ff6a3d` | `#ffc94d` | `#2a1a12` | Fraunces 600 | Inter |
| **Electric** | launches, waitlists, tech, events | `#f5f6ff` | `#4b4bff` | `#18d4a5` | `#10112b` | Bricolage Grotesque 800 | Inter |
| **Garden** | weddings, retreats, nature, care | `#f3f7f0` | `#2f7d4f` | `#e8a33d` | `#14261b` | Instrument Serif 400 | Instrument Sans |
| **Candy** | parties, kids, creators, community | `#fff4f8` | `#ff3d8b` | `#7c5cff` | `#2b0f1e` | Unbounded 700 | DM Sans |
| **Ocean** | travel, bookings, clinics, finance | `#f2f8fb` | `#0e7fa6` | `#ff8a5b` | `#0c2430` | Space Grotesk 700 | Space Grotesk |
| **Studio** | portfolios, agencies, proposals | `#f7f5f2` | `#e4472b` | `#1f3dff` | `#151515` | Syne 800 | Inter |

- Light page by default, always tinted, never plain `#f5f5f5` or pure gray. Dark only when the
  person asks for it.
- One accent carries buttons, picks, links and highlights; the second color appears in art and
  small touches only. Make tints for surfaces: `color-mix(in oklab, var(--accent) 12%, white)`.
- Fonts from Google Fonts: one `<link>` with `display=swap` and both families, plus
  `<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>`. Best practice when you can:
  ship the two fonts with the app instead (woff2, latin subset, only the weights used),
  `@font-face` with `font-display: swap`, and `<link rel="preload" as="font" type="font/woff2"
  crossorigin>` for the title font. First paint on phones then comes up to a second sooner. Titles big and
  tight (`clamp(2.5rem, 7vw, 4.5rem)`, `letter-spacing: -0.03em`, `text-wrap: balance`); text 16
  to 18px, line height 1.5 to 1.6.

## 2. Lay it out like a page, not a card

- **A hero that earns the first screen:** eyebrow (who it's from), a big title, one line on what
  it is, and the main action visible without scrolling. Give it art (step 3) beside or behind it.
- On desktop use the width: two columns (story and art on one side, the action on the other), or a
  wide hero with the content below. Never a 480px column in the middle of empty space.
- On phones: full width, 16 to 20px side padding, no card inside a card, no wasted margins, the
  main button full width and sticky at the bottom when the page is long.
- Group with space and tinted panels, not boxes with borders everywhere. Radius 14 to 24px on
  panels, 999px on chips and pills, the same everywhere.
- Real content near the top: prices, dates, the place, who's coming, what's taken. Show it as
  designed pieces (date chips, a small schedule, avatars, counts), not as a plain list.

## 3. Bring it to life

- **Art:** the person's photos when they give some. Otherwise draw it: an inline SVG of soft
  shapes in the accent and second color (overlapping circles, arcs, a blob, a grid of dots), a
  `radial-gradient` glow, or a pattern. If you have an image-search tool (Unsplash, for
  example), a fitting photo with its credit is great. Never guess a photo address: a broken
  image is worse than none.
- **Icons:** inline SVG with one stroke width. No emoji as icons.
- **Motion:** content rises in on load (`opacity` and `translateY(12px)`, 400 to 600 ms,
  staggered by 60 ms); buttons lift on hover and press down on tap; picks pop (`scale`). Keep it
  under a second and wrap it in `@media (prefers-reduced-motion: no-preference)`.
- **Controls you'd be proud of:** choices as big tappable chips or cards, not a `<select>` with
  six options; times as a row of slot chips; dates as a strip of day chips for the next two weeks
  when the range is short; a stepper for small numbers. Every control at least 44px tall, with a
  visible focus ring in the accent.

## 4. Every state is designed

- **Empty:** a small drawing, a friendly sentence and the action ("No bookings yet. Share your
  link and they'll show up here."), never a bare "No data".
- **Loading:** skeleton shapes where the content will be, never "Loading…" alone.
- **Success:** a moment of delight: a big check that pops, the details they sent back to them, a
  burst of confetti in the accent colors for bookings, sign-ups and RSVPs, and what happens next.
- **Errors:** next to the field, in plain words, saying how to fix it. Keep what they typed.

## 5. Copy

Write like the owner talking to a guest: specific and warm ("Saturday 9 January at the lake
house. Lunch is on us."). No lorem ipsum, no "Submit", no "Welcome to our app". Buttons say what
happens: "Book Saturday at 10:00", "Save my seat". The `<title>` and `og:title` name the thing
("Lake house lunch · RSVP"), never a round of your work ("v3", "draft"): visitors see them.

## 6. Check before you deploy

Look at it at 390px and 1280px wide (a headless browser screenshot when you can) and fix these
tells of a default page:

- gray background with one white centered card; black or default-blue buttons
- system fonts or a single font for everything; titles under 32px
- a native date picker or a long `<select>` where chips would do
- no art, no color, no motion; nothing that says what the subject is
- a purple-to-blue gradient on white, glassy cards on dark, emoji icons
- empty, loading or success states left plain; text under 16px on phones

Forms and surveys made with `form` are drawn by WarpCloud: give them an `accent`, a `font` and a
`cover` that fit the subject (see make-form). Pages shared with `share` follow the same rules
(see page-ready).
