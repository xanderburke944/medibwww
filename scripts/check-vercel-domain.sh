#!/usr/bin/env bash
set -Eeuo pipefail

# Public deployment checks for a Vercel-hosted static site.
# Override DOMAIN and EXPECTED_CANONICAL in the environment when needed.
DOMAIN="${DOMAIN:-mediburgh.co.za}"
EXPECTED_CANONICAL="${EXPECTED_CANONICAL:-https://${DOMAIN}/}"
TIMEOUT="${TIMEOUT:-20}"
TLS_MIN_DAYS="${TLS_MIN_DAYS:-14}"
BASE_URL="https://${DOMAIN}"
TMP_DIR="$(mktemp -d)"
FAILURES=0

cleanup() {
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT

log() {
  printf '[%s] %s\n' "$1" "$2"
}

pass() {
  log PASS "$1"
}

fail() {
  log FAIL "$1"
  FAILURES=$((FAILURES + 1))
}

fetch() {
  local url="$1"
  local headers="$2"
  local body="$3"
  curl --silent --show-error --location --max-time "$TIMEOUT" \
    --dump-header "$headers" --output "$body" "$url"
}

check_status_and_url() {
  local url="$1"
  local expected_url="$2"
  local result status final_url
  result="$(curl --silent --show-error --location --max-time "$TIMEOUT" \
    --output /dev/null --write-out '%{http_code}\n%{url_effective}' "$url")" || {
    fail "$url could not be reached"
    return
  }
  status="$(printf '%s\n' "$result" | sed -n '1p')"
  final_url="$(printf '%s\n' "$result" | sed -n '2p')"
  if [[ "$status" != "200" ]]; then
    fail "$url returned HTTP $status"
  else
    pass "$url returned HTTP 200"
  fi
  if [[ "$final_url" == "$expected_url" ]]; then
    pass "$url resolved to $expected_url"
  else
    fail "$url resolved to $final_url; expected $expected_url"
  fi
}

check_header() {
  local headers="$1"
  local name="$2"
  local expected="$3"
  if grep -Eiq "^${name}:[[:space:]]*${expected}[[:space:]]*$" "$headers"; then
    pass "$name is $expected"
  else
    fail "$name is missing or does not equal $expected"
  fi
}

printf 'Vercel domain monitor: %s\n' "$DOMAIN"
printf 'Expected canonical: %s\n' "$EXPECTED_CANONICAL"
printf 'Checked at: %s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')"

# DNS must resolve before the HTTPS checks can be meaningful.
if command -v dig >/dev/null 2>&1; then
  DNS_RECORDS="$(dig +short A "$DOMAIN" 2>/dev/null || true)$(dig +short AAAA "$DOMAIN" 2>/dev/null || true)"
else
  DNS_RECORDS="$(getent ahosts "$DOMAIN" 2>/dev/null | awk '{print $1}' | sort -u || true)"
fi
if [[ -n "$DNS_RECORDS" ]]; then
  pass "$DOMAIN resolves in DNS"
else
  fail "$DOMAIN has no A/AAAA resolution"
fi

# Verify the certificate is present and not close to expiry.
if command -v openssl >/dev/null 2>&1 && \
   printf '\n' | timeout "$TIMEOUT" openssl s_client -servername "$DOMAIN" -connect "${DOMAIN}:443" 2>/dev/null | \
   openssl x509 -noout -checkend "$((TLS_MIN_DAYS * 86400))" >/dev/null 2>&1; then
  pass "TLS certificate is valid for at least ${TLS_MIN_DAYS} days"
else
  fail "TLS certificate is missing, invalid, or expires within ${TLS_MIN_DAYS} days"
fi

PAGE_HEADERS="$TMP_DIR/page.headers"
PAGE_BODY="$TMP_DIR/page.html"
if fetch "$BASE_URL/" "$PAGE_HEADERS" "$PAGE_BODY"; then
  pass "HTTPS homepage is reachable"
  check_header "$PAGE_HEADERS" 'X-Content-Type-Options' 'nosniff'
  check_header "$PAGE_HEADERS" 'X-Frame-Options' 'DENY'
  check_header "$PAGE_HEADERS" 'Referrer-Policy' 'strict-origin-when-cross-origin'
  check_header "$PAGE_HEADERS" 'Permissions-Policy' 'camera=\(\), microphone=\(\), geolocation=\(\)'
  if grep -Fq "<link rel=\"canonical\" href=\"${EXPECTED_CANONICAL}\"" "$PAGE_BODY"; then
    pass "homepage contains the expected canonical URL"
  else
    fail "homepage does not contain the expected canonical URL"
  fi
  if grep -Eiq '<title>[^<]*MediBurgh' "$PAGE_BODY"; then
    pass "homepage contains the MediBurgh title"
  else
    fail "homepage title does not contain MediBurgh"
  fi
else
  fail "homepage request failed"
fi

ROBOTS_HEADERS="$TMP_DIR/robots.headers"
ROBOTS_BODY="$TMP_DIR/robots.txt"
if fetch "$BASE_URL/robots.txt" "$ROBOTS_HEADERS" "$ROBOTS_BODY"; then
  if grep -Eiq '^HTTP/[0-9.]+ 200' "$ROBOTS_HEADERS"; then
    pass "robots.txt returned HTTP 200"
  else
    fail "robots.txt did not return HTTP 200"
  fi
  if grep -Fq "Sitemap: ${EXPECTED_CANONICAL}sitemap.xml" "$ROBOTS_BODY"; then
    pass "robots.txt points to the expected sitemap"
  else
    fail "robots.txt does not point to ${EXPECTED_CANONICAL}sitemap.xml"
  fi
else
  fail "robots.txt request failed"
fi

SITEMAP_HEADERS="$TMP_DIR/sitemap.headers"
SITEMAP_BODY="$TMP_DIR/sitemap.xml"
if fetch "$BASE_URL/sitemap.xml" "$SITEMAP_HEADERS" "$SITEMAP_BODY"; then
  if grep -Eiq '^HTTP/[0-9.]+ 200' "$SITEMAP_HEADERS"; then
    pass "sitemap.xml returned HTTP 200"
  else
    fail "sitemap.xml did not return HTTP 200"
  fi
  if grep -Fq "<loc>${EXPECTED_CANONICAL}</loc>" "$SITEMAP_BODY"; then
    pass "sitemap.xml contains the expected canonical URL"
  else
    fail "sitemap.xml does not contain ${EXPECTED_CANONICAL}"
  fi
else
  fail "sitemap.xml request failed"
fi

ASSET_HEADERS="$TMP_DIR/asset.headers"
ASSET_BODY="$TMP_DIR/asset.webp"
if fetch "$BASE_URL/assets/mediburgh-primary-logo-transparent.webp" "$ASSET_HEADERS" "$ASSET_BODY"; then
  if grep -Eiq '^HTTP/[0-9.]+ 200' "$ASSET_HEADERS"; then
    pass "logo asset returned HTTP 200"
  else
    fail "logo asset did not return HTTP 200"
  fi
  if grep -Eiq '^Cache-Control:.*max-age=86400.*s-maxage=86400' "$ASSET_HEADERS"; then
    pass "logo asset has the expected Vercel cache policy"
  else
    fail "logo asset is missing the expected Vercel cache policy"
  fi
else
  fail "logo asset request failed"
fi

if (( FAILURES > 0 )); then
  printf '\n%d check(s) failed.\n' "$FAILURES" >&2
  exit 1
fi

printf '\nAll Vercel domain checks passed.\n'
