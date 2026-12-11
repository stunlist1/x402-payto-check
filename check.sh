#!/usr/bin/env bash
# x402 payTo check: for each endpoint, fetch its 402, read accepts[].payTo, then
# confirm each payTo is listed in https://<host>/.well-known/x402. No secrets, no payments.
set -u
bad=0
for url in $URLS; do
  host=$(printf '%s' "$url" | sed -E 's#^https?://([^/]+).*#\1#')
  hdr=$(curl -s -m 20 -D - -o /tmp/x402body "$url")
  code=$(printf '%s' "$hdr" | head -1 | awk '{print $2}')
  if [ "$code" != "402" ]; then echo "::warning::$url returned HTTP $code, not 402 (no x402 terms to check)"; continue; fi
  pay=$(cat /tmp/x402body | grep -oiE '"payTo"[[:space:]]*:[[:space:]]*"[^"]+"' | sed -E 's/.*"([^"]+)"$/\1/' | sort -u)
  if [ -z "$pay" ]; then pay=$(printf '%s' "$hdr" | grep -i '^payment-required:' | cut -d: -f2- | tr -d ' \r' | base64 -d 2>/dev/null | grep -oiE '"payTo"[[:space:]]*:[[:space:]]*"[^"]+"' | sed -E 's/.*"([^"]+)"$/\1/' | sort -u); fi
  if [ -z "$pay" ]; then echo "::warning::$url: 402 had no payTo found"; continue; fi
  wk=$(curl -s -m 20 "https://$host/.well-known/x402")
  for p in $pay; do
    if printf '%s' "$wk" | grep -qiF "$p"; then echo "OK   $url payTo $p is listed in /.well-known/x402"
    else echo "::error::REVIEW $url payTo $p is NOT listed in https://$host/.well-known/x402"; bad=1; fi
  done
done
echo "Live pre-payment check with grade and price rules: https://stunlist.com/x402/preflight?ref=ghaction (free first check: https://stunlist.com/free-first-check?ref=ghaction)"
if [ "$bad" = 1 ] && [ "$FAIL" = "true" ]; then exit 1; fi
