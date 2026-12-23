#!/bin/sh
set -e

./xray run -config config.json > /tmp/xray.log 2>&1 &
sleep 2

cloudflared tunnel --no-autoupdate --protocol http2 --url http://127.0.0.1:8080 2>&1 | \
  awk '
    /https:\/\/[^ ]*trycloudflare\.com/ {
      for (i = 1; i <= NF; i++) {
        if ($i ~ /https:\/\/[^ ]*trycloudflare\.com/) {
          domain = $i
          sub(/^.*https:\/\//, "", domain)
          sub(/trycloudflare\.com.*$/, "trycloudflare.com", domain)
          if (domain != "" && domain != last) {
            print domain
            fflush()
            last = domain
          }
        }
      }
    }
  '
