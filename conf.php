;<?php http_response_code(403); /*
; config file for PrivateBin — Railway template defaults.
;
; Based on upstream cfg/conf.sample.php (PrivateBin 2.1.1), trimmed
; to the settings this deployment pins. Everything not set here
; falls back to PrivateBin's built-in defaults.
;
; Baked into the image at /srv/cfg/conf.php. The entrypoint
; re-derives `basepath` from the live RAILWAY_PUBLIC_DOMAIN on
; every boot; the [traffic] header makes the rate limiter see the
; real visitor IP behind the Railway edge instead of one shared
; edge IP for every visitor.

[main]
; (optional) set a project name to be displayed on the website
name = "PrivateBin"

; The full URL, with the domain name and directories that point to the
; PrivateBin files, including an ending slash (/). Essential for
; Opengraph images. Re-derived from RAILWAY_PUBLIC_DOMAIN at boot;
; when no domain is known yet this stays commented and PrivateBin
; guesses the base URL from the request.
; basepath = "https://privatebin.example.com/"

; enable or disable the discussion feature, defaults to true
discussion = true

; preselect the discussion feature, defaults to false
opendiscussion = false

; enable or disable the password feature, defaults to true
password = true

; enable or disable the file upload feature, defaults to false
fileupload = false

; preselect the burn-after-reading feature, defaults to false
burnafterreadingselected = false

; which display mode to preselect by default, defaults to "plaintext"
defaultformatter = "plaintext"

; size limit per document or comment in bytes, defaults to 10 Megabytes
sizelimit = 10485760

; by default PrivateBin uses the "bootstrap5" template
templateselection = false
availabletemplates[] = "bootstrap5"
availabletemplates[] = "splitview"
availabletemplates[] = "modern"

; language selection menu, defaults to false (browser language guessed)
languageselection = false

; Let users create a QR code for sharing the document URL
qrcode = true

; Let users send an email sharing the document URL
email = true

[expire]
; expire value that is selected per default
default = "1week"

[expire_options]
; seconds per expiration period, or 0 if it should never expire
5min = 300
10min = 600
1hour = 3600
1day = 86400
1week = 604800
1month = 2592000
1year = 31536000
never = 0

[formatter_options]
; available formatters, their order and their labels
plaintext = "Plain Text"
syntaxhighlighting = "Source Code"
markdown = "Markdown"

[traffic]
; time limit between calls from the same IP address in seconds
limit = 10

; the Railway edge terminates TLS and forwards the visitor IP in
; X-Forwarded-For — without this, every visitor looks like one IP
; and the 10-second limit would throttle the whole site as one client
header = "X_FORWARDED_FOR"

[purge]
; minimum time limit between two purgings of expired documents
limit = 300

; maximum amount of expired documents to delete in one purge
batchsize = 10

[model]
; name of data model class to load and directory for storage
; the default model "Filesystem" stores everything in the filesystem
class = Filesystem
[model_options]
dir = PATH "data"
