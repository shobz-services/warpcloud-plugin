# Templates: Copy to my cloud

## Using one

The person shares a copy page (`…/copy/guestbook-ana`) or says "copy this into my cloud":

1. `copy` with `from` and `check: true`. It says what the template is, what a copy gets (code,
   tables, starter rows, schedules) and which settings and secrets it needs.
2. Show the person a short plan: the name and address, the project, and each setting it needs.
   Ask for the values (secrets in `secrets`, never made up). A secret the person's account
   already has: ask whether the copy should use it (`account_secrets: { NAME: true }`).
3. `copy` with a `name`, and `address`, `project`, `for`, plain settings, `secrets` and `account_secrets` as agreed.

The copy is theirs: its own address, its own database with the same tables (empty, plus any
starter rows its maker chose), the same code. Change it like any app (`app_files` first).

## Making one

"Let others use my app", "make it a template": `update_app` with
`template: { on: true, about: "<a line on what it is>" }`. Add `rows` only for tables of starter
data (a menu, a price list); never tables with people's data. Give the person its copy page.
Copies never get the original's people, sign-ins, Storage files, logs or secret values, and
`template: { on: false }` stops new copies (copies already made stay theirs).
