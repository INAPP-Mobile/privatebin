# PrivateBin

[![Deploy on Railway](https://railway.app/button.svg)](https://railway.com/deploy/privatebin?utm_campaign=privatebin)

![PrivateBin paste form](assets/privatebin-ui.png)

Screenshot: the PrivateBin paste form (bootstrap5 template) — upstream screenshot (privatebin.info, v1.7.3), showing the paste editor that ships with this template. A live screenshot of the deployed 2.1.1 UI replaces this before publish.

PrivateBin is a minimalist, open-source online pastebin where the server has zero knowledge of pasted data — text is encrypted and decrypted in the browser using 256-bit AES, so the server never sees the plaintext. This template ships PrivateBin 2.1.1 (Zlib license) pinned by digest as a single service with pastes stored on a persistent volume — no database, no accounts, no setup wizard — so the deploy form has zero fields.

## Source Repository

[https://github.com/INAPP-Mobile/privatebin](https://github.com/INAPP-Mobile/privatebin)

## Deploy and Host

One click deploys a single PrivateBin service with a persistent volume at `/srv/data` (pastes and comments survive redeploys). The first boot lands straight on the working paste form — there is nothing to configure. Railway's injected `PORT` is honored on every boot, the rate limiter reads the real visitor IP from `X-Forwarded-For`, and the public URL is derived from the live domain.

What gets deployed:

- **privatebin** — PrivateBin 2.1.1 (nginx + PHP-FPM 8.5) with filesystem storage on volume `/srv/data`

Paste text, pick an expiry (1 week by default), optionally set a password or burn-after-reading, and share the link — only someone with the link (and the password, if set) can read it.

## Why Deploy

- **Zero-knowledge by design:** pastes are encrypted in the browser with 256-bit AES — the server stores ciphertext only.
- **Zero-fuss start:** no database service, no accounts, no wizard — the first boot is already a working pastebin.
- **Always-on by design:** the pastebin runs continuously, so your links stay live.
- **Private by default:** pastes live on infrastructure you control, with expiry and burn-after-reading built in.

## Common Use Cases

- Share code snippets, logs, or config with a link that expires on its own.
- Pass secrets or credentials to a teammate without leaving them in chat history.
- Host a team pastebin with discussion, password protection, and burn-after-reading.
- Replace a public paste service with one where the server never sees plaintext.

## Configuration

| Variable | Default | What it does |
|---|---|---|
| `PORT` | _(injected by Railway)_ | nginx is remapped to the injected port on every boot. |
| `RAILWAY_PUBLIC_DOMAIN` | _(derived at boot)_ | The public domain; PrivateBin's `basepath` is re-derived from it on every boot. |
| `CONFIG_PATH` | `/srv/cfg` (baked) | Where PrivateBin reads `conf.php` from. |

Pinned in `conf.php` (baked into the image): Filesystem model with pastes at `/srv/data`, 10 MB size limit, 1-week default expiry (5 min – 1 year + never), discussion and password protection on, file upload off, rate limit 10 s per IP keyed on `X-Forwarded-For`.

### Deployment Dependencies

- Plan: Hobby; one service.
- Runtime: PrivateBin 2.1.1 (nginx + PHP-FPM 8.5 on Alpine).
- Port: Railway's injected `PORT`, honored on every boot (default 8080).
- Persistence: one Railway volume at `/srv/data`.
- Healthcheck: `/` (the paste form, unauthenticated 200 when nginx + PHP-FPM are up).
