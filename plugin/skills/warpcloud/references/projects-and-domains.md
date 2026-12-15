# Projects and domains

A project keeps work that belongs together (a client, a launch, a course, an event) at its own
address, so a client sees only their things. Home is the default project: links and apps go there
when no project is given.

## Which project

1. Know the person's projects: `account` (or `list_projects`) once per chat.
2. Match what they said: "send this to Acme" → Acme; "save this for me" → Home.
3. Only Home exists: use Home without asking, and say where it went.
4. They have projects and it isn't clear: ask once, in one line, listing them plus "Home".
5. Keep the choice for the rest of the chat until they say otherwise.
6. Wrong place right after a share: share it again into the right project, `unshare` the first
   link (it was only just made), and give the new address.

Apps and forms take `project` too; an app keeps its own address wherever it's listed.

## Make one (agree its address first)

Offer a project when they name a client or recurring work that has none, or on the second thing
for the same client.

1. `create_project` with the name and `check: true`. It creates nothing and answers with the
   address it would get, like `maya.<links>/acme/`, and whether their plan allows subdomains.
2. Ask in one line: "I'll put Acme at maya.warpcloud.link/acme/. OK, or another name?" Offer
   their own subdomain (`acme.<links>`) only on a paid plan.
3. Create it with what they confirmed: `path`, or `subdomain` for their own subdomain. Add
   `for: "client"` when the client should see a front page listing everything shared with them;
   otherwise the front page stays private (each link still works for whoever has it).
4. Reply with the address and its Settings lines (front page for whom, protection).

## Change one

`update_project`: `name`, `description`, `for` (who sees the front page; ask before `public`),
`password` or `viewers` for the whole project (see `references/access.md`), a new `path`, or `subdomain`
(paid; `null` moves it back to a path). Old addresses keep forwarding, so links already sent keep
working: say so when you move one.

## Their own domain

"Put the Acme project on files.acme.com", "use my domain": `connect_domain` with the domain and
the project (leave project out for Home). Pro includes 1 domain, Max 10.

- Suggest a name under their domain (files.acme.com, share.acme.com). A bare acme.com only works
  where their DNS provider allows a CNAME at the root; say so before connecting one.
- Give them the DNS record exactly as returned: type, name and value, and where to add it
  (wherever their domain's DNS is managed). On a provider with a proxy switch, the record must be
  "DNS only".
- It goes live a few minutes after the record is in place, with its own certificate; DNS can take
  up to a day. When they say it's added, call `connect_domain` again with the same domain and relay
  any problem it reports.
- Once live, the project's links use the new address and links already sent keep working. Don't
  re-share anything.
- "Connected to another account": the error names a TXT record that proves it's theirs; pass it
  on, then connect again once it's added. To stop using it: `connect_domain` with `remove: true`.
