# PrivateBin 2.1.1 wrapper for Railway (one-click template).
#
# Upstream: PrivateBin/PrivateBin, Zlib/libpng license, 8,785 stars.
# A minimalist, open-source online pastebin where the server has zero
# knowledge of pasted data — text is encrypted/decrypted in the browser
# using 256-bit AES (GCM). No accounts, no setup wizard: the deploy
# lands on a working paste form. The template ships a single service
# from this repo.
#
# Pin: manifest-list digest for the 2.1.1 tag (amd64 image
# sha256:b953edd41ba4a5ac0fc1860ccf0aeacdadac1eb1ab90ba37eedf7db607603e99).
# Digest-only refs (no tag) — Railpack 0.43.0 fails to detect a
# Dockerfile whose FROM carries both a tag and a digest (proven
# 2026-11-05, TimeTagger).
#
# Why the official nginx-fpm-alpine image instead of a PHP re-base:
# - It is upstream's own all-in-one image (nginx + php-fpm 8.5 on
#   Alpine, s6-supervised) and already bundles the exact PrivateBin
#   release, so there is no build-time PHP/composer step to drift.
# - It reads its config from $CONFIG_PATH (/srv/cfg/conf.php) and
#   stores pastes under /srv/data (Filesystem model) — one volume,
#   no database companion.
#
# PORT: the image's nginx listens on fixed port 8080 (site.conf).
# Railway injects its own PORT, so the entrypoint rewrites both
# listen lines to $PORT on every boot (same sed pair as the
# Yamtrack nginx remap, 2026-11-19).
#
# USER root: Railway mounts persistent volumes root-owned; the
# image normally runs as UID 65534, which cannot write a
# root-owned /srv/data. The entrypoint runs as root only long
# enough to remap the port, derive basepath, and chown the volume
# to 65534:82, then drops to the app user with s6-setuidgid —
# php-fpm refuses to run as root without a pool `user` directive
# (proven 2026-12-03, first e2e boot), and the image is designed
# to run entirely as 65534.
#
# Config: conf.php is baked into the image at /srv/cfg/conf.php
# (Filesystem model, dir /srv/data, traffic limiter keyed on
# X-Forwarded-For so the Railway edge IP does not rate-limit every
# visitor as one client). The entrypoint re-derives `basepath` from
# the live RAILWAY_PUBLIC_DOMAIN on every boot (Spliit/Grist
# lesson) so OpenGraph links point at the real public URL.
#
# Healthcheck is "/" — the paste form, unauthenticated 200 in
# every state (no redirect, no login gate).
#
# No Docker HEALTHCHECK: rely on Railway's external healthcheckPath.
FROM privatebin/nginx-fpm-alpine@sha256:2e2674fa2f8b18a263fe5577841a6959c5954cd09b9a5476d80a422c277f5a1a

USER root

# PrivateBin 2.1.1 on nginx + php-fpm 8.5 (Alpine). curl is added for
# in-container debugging only.
RUN apk add --no-cache curl

# Deploy-form defaults baked in: PrivateBin needs no credentials and
# no setup, so the deploy form is zero-field (see template-vars.json).
# All behaviour lives in conf.php, baked into the image.
COPY conf.php /srv/cfg/conf.php

COPY entrypoint.sh /railway-entrypoint.sh
RUN chmod +x /railway-entrypoint.sh

EXPOSE 8080

# ENTRYPOINT (not CMD): the upstream image's ENTRYPOINT is
# /etc/init.d/rc.local (s6-svscan). Our shell script remaps nginx to
# $PORT, derives basepath from the live domain, then execs the
# upstream entrypoint so PID 1 stays s6 and signals propagate.
ENTRYPOINT ["/railway-entrypoint.sh"]

LABEL org.opencontainers.image.source="https://github.com/INAPP-Mobile/privatebin"
