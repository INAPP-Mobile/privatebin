#!/bin/sh
# Railway entrypoint for PrivateBin: remap nginx to Railway's PORT,
# derive basepath from the live public domain, then start the
# upstream s6 entrypoint.
#
# - PORT: the image's nginx listens on fixed port 8080 (site.conf);
#   Railway injects PORT, so rewrite both listen lines every boot
#   (Yamtrack sed pair, 2026-11-19).
# - basepath: PrivateBin uses it for OpenGraph links. It is
#   re-derived from the live RAILWAY_PUBLIC_DOMAIN on every boot
#   (Spliit/Grist lesson): the first boot may run before a domain
#   attaches, and the sed below picks it up on the next boot. When
#   no domain is known yet the line stays commented and PrivateBin
#   guesses the base URL from the request.
# - /srv/data is the volume (Filesystem model, pastes + comments).
#   The wrapper runs as root (house style) so the root-owned
#   Railway volume is writable; the upstream entrypoint still runs
#   nginx + php-fpm exactly as designed.
# - conf.php is baked into the image at /srv/cfg/conf.php. If it is
#   somehow missing, write the minimal config PrivateBin requires
#   ([model] + [model_options]) so the app still boots.
set -e

PORT="${PORT:-8080}"

# 1. nginx listens on Railway's PORT.
sed -i "s/^    listen 8080 default_server;/    listen ${PORT} default_server;/; s/^    listen \[::\]:8080 default_server;/    listen [::]:${PORT} default_server;/" /etc/nginx/http.d/site.conf
echo "nginx listen lines: $(grep -E 'listen' /etc/nginx/http.d/site.conf | tr '\n' ' ')"

# 2. Volume layout (idempotent on every boot).
mkdir -p /srv/data /srv/cfg
echo "Volume contents: $(ls /srv/data/ 2>&1 | tr '\n' ' ')"

# 3. Config must exist — the image bakes it in, but never boot
#    without [model]/[model_options] (Configuration.php throws).
if [ ! -f /srv/cfg/conf.php ]; then
  echo "conf.php missing — writing minimal Filesystem config" >&2
  printf ';<?php http_response_code(403); /*\n[main]\n[expire]\ndefault = "1week"\n[expire_options]\n5min = 300\n10min = 600\n1hour = 3600\n1day = 86400\n1week = 604800\n1month = 2592000\n1year = 31536000\nnever = 0\n[traffic]\nlimit = 10\nheader = "X_FORWARDED_FOR"\n[model]\nclass = Filesystem\n[model_options]\ndir = PATH "data"\n' > /srv/cfg/conf.php
fi

# 4. Re-derive basepath from the live public domain on every boot.
if [ -n "$RAILWAY_PUBLIC_DOMAIN" ]; then
  sed -i "s|^; basepath = .*|basepath = \"https://${RAILWAY_PUBLIC_DOMAIN}/\"|" /srv/cfg/conf.php
  echo "basepath: $(grep -E '^basepath' /srv/cfg/conf.php || echo '(commented)')"
fi

exec /etc/init.d/rc.local
