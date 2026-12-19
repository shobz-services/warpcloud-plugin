# Make a form or survey

A form is an app with no code: you write its questions, call `form`, and it's live at its own
address (`rsvp-maya.<links>`). WarpCloud draws the page (phones, keyboards and screen readers
included), checks every answer, keeps each response as a row of the form's own database, and emails
the person when responses come in. You never write HTML, code or a table for it.

Use `deploy` (`references/build-app.md`) instead only when the person needs what a form can't do:
payments, logic beyond showing questions, their own page design, or answers that change other data.

## Agree the plan first

Before a new form goes live, show the person one short plan and wait for "OK":

> Here's the plan. OK?
> - **Questions:** name, email, coming? (yes/no), food (if coming), anything else
> - **Address:** rsvp-maya.warpcloud.link · **Project:** Home
> - **Who can answer:** anyone with the link (not on Google)
> - **Closes:** Friday 18:00 your time, or after 40 responses
> - **Your emails:** one per response (or a daily summary, or none)

Get the address from `form` with `check: true` (with the form, `name`, `address`, `project`,
`for`): it makes nothing and says whether the address is free. Draft it `for: "me"` first when
they want to try it before sending it out.

In AI apps that draw a form or a card, `form` itself shows the plan and the person confirms there:
don't ask again in words. Elsewhere it returns the plan as text: show it, wait for OK, then call
`form` again with `confirmed: true`.

## Make one

Call `form` with `form` as one object:

```json
{
  "title": "Summer party",
  "description": "Saturday 12 July, from 6 pm on the roof. Tell us if you can make it.",
  "fields": [
    { "label": "Your name", "kind": "text", "required": true },
    { "label": "Email", "kind": "email", "required": true },
    { "label": "Are you coming?", "kind": "yes_no", "required": true },
    { "label": "Bringing anyone?", "kind": "number", "min": 0, "max": 3, "showIf": { "field": "are_you_coming", "is": "yes" } },
    { "label": "Food", "kind": "choices", "options": ["Vegetarian", "Vegan", "Gluten-free"], "other": true, "showIf": { "field": "are_you_coming", "is": "yes" } },
    { "label": "Anything else?", "kind": "long_text" }
  ],
  "thanks": { "title": "See you there", "message": "We'll send the address a week before." }
}
```

- **title** (required) and **description** (a few lines; blank lines make paragraphs).
- **type**: `"form"` (every question on one page, the default) or `"survey"` (one question at a
  time with a progress bar; sections become steps). Use survey for feedback, NPS and research;
  form for sign-ups, RSVPs, applications and contact forms.
- **fields**: the questions, in order. Each has a `label` and a `kind`, and may have `required`,
  `help` (a line under the label), `placeholder` and `id` (the column name; made from the label
  when left out, like `are_you_coming` above: use that id in `showIf`).
- **submit**: the button's words. **thanks**: `{ "title", "message" }`, or
  `{ "redirect": "https://…" }` to send people on.
- **accent**: the form's colour, `"#rrggbb"`: its panel, art, buttons and picks. Pick one that fits
  the subject (coral for a party, deep green for a wedding, cobalt for a launch); left out, one is
  picked from the title.
- **font**: `"modern"` (clean, the default), `"elegant"` (serif titles: weddings, studios, invitations)
  or `"friendly"` (round and bold: parties, community, kids).
- **cover**: a photo for the panel beside the questions (on phones, above them): send it in `files`
  (`cover.jpg`, base64) and name it here, or give an https address. Without one, WarpCloud draws art
  in the form's colours. Use the person's own photo when they have one.
- **look**: `"vivid"` (colour and art, the default) or `"quiet"` (white paper, for a plain form
  the person asks for).
- **signIn**: `true` makes people confirm their email with a code first; their email is kept with
  the response. **onePerPerson**: `true` (with signIn) allows one response per person.

## Kinds of question

| kind | what people do | options |
|---|---|---|
| `text`, `long_text` | type a line, or a paragraph | `placeholder` |
| `email`, `phone`, `url` | type one (checked) | |
| `number` | type a number | `min`, `max` |
| `date`, `time` | pick one | |
| `choice` | pick one (radio buttons; keys A, B, C…) | `options`, `other: true` adds a write-in |
| `choices` | pick several | `options`, `other`, `min`, `max` (picks) |
| `dropdown` | pick one from a list (long lists) | `options` |
| `rating` | stars | `max` (3–10, default 5) |
| `scale` | a row of numbers | `min` (0 or 1), `max` (≤ 10), `labels: { "min": "Not likely", "max": "Very likely" }` |
| `nps` | 0–10 "how likely are you to recommend…": a scale that sums up as an NPS | `labels` |
| `yes_no` | Yes or No | |
| `consent` | tick a box ("I agree to…"); `required` makes it a must | |
| `file` | attach files (up to 100 MB each), kept private to the person | `accept: ["pdf", "image", ".docx"]`, `maxFiles` |
| `hidden` | nothing: filled from the address, like `?source=newsletter` | `default` |
| `statement` | reads a paragraph between questions | |
| `section` | a heading; in a survey, starts a new step | |

`showIf: { "field": "<id of an earlier question>", "is": "Yes" }` (or `isNot`, or
`answered: true`) shows a question only when it applies. On a section it covers the whole section.
Questions that aren't showing are never required.

Any question can be filled in from the address: `https://rsvp-maya.<links>/?email=ana@acme.com`.

## Who can answer, and when

- `for`: anyone with the link answers by default. `public` lets it show up on Google (ask first).
  `me` keeps it to the person while you draft it.
- `taking_responses: false` closes it (its page says so; what came in stays); `true` opens it again.
- `closes_at` closes it by itself (`"2027-01-31T18:00:00+01:00"`); `limit` stops it after that many
  responses (first come, first served: an event with 40 places).
- `notify`: `each` (the default: an email with the answers, a few minutes apart), `daily`, or `off`.

Change these later with `update_app` (the same names), without touching the questions.

## Change the questions

Call `form` again with `app` and the whole new `form`. The address stays, and so does every
response: new questions start empty, removed ones keep their answers in the table. Keep a
question's `id` when you reword it, so its answers stay in one column.

## Read the answers

- `responses` with the app: how many, what each question adds up to (picks with their shares,
  averages, NPS, the latest words), and the newest responses in full. Pass `offset` for older ones.
- Anything else (filters, counts by day, who said what): `sql` on the app, table `responses`.
  One row per response: `id`, `submitted_at` (UTC, ISO), `respondent` (the email, with signIn),
  then a column per question by its id. Several picks are a JSON array (`json_each` reads them),
  yes/no and consent are 1 or 0, files are a JSON list of `{ name, size, type, key }`.

```sql
SELECT value AS food, COUNT(*) AS n FROM responses, json_each(responses.food) GROUP BY value ORDER BY n DESC;
```

- The person sees the same on the form's page in their WarpCloud, with charts, every response,
  a CSV download and links to the files people sent.

## Agents can answer too

`GET <address>?format=json` describes the questions; `POST <address>` with JSON
`{ "<id>": answer }` sends a response (`choices` as a list, `yes_no` as true or false). Use the ids
from `?format=json` exactly: the reply lists any key it `ignored`. Forms with signIn or files need a
person.

## Good forms

- Ask only what the person will use. Five questions get more answers than fifteen.
- Put required questions first and mark only what's truly needed.
- Use `choice` over `text` wherever the answers are known; add `other` when they might not be.
- For surveys, one idea per question, and end with an open `long_text` ("Anything else?").
- Never ask for passwords or card numbers in a form; the page says so to the people answering.

## Copies

Someone shares a form's copy page (`…/copy/<name>`): `copy` it like an app (see `references/app-templates.md`); the copy has the same questions and look, and no responses. To let others copy the
person's form, `update_app` with `template: { on: true, about }` and give them its copy page.

## Tell the person

Reply with the address, what it asks in a line, then the Settings lines from the reply (who can
answer, when it closes, the response limit, the emails they get, sign-in) and how to change them.
Open the address once (or your web fetch tool) to check it draws before you hand it over.
When asked how it's going, call `responses` and answer with the numbers that matter.
