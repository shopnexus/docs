#!/usr/bin/env bash
# signin.sh <email> <out.json>: email-code sign-in on dev (code read from the server log), tokens to out (600).
set -euo pipefail
API=https://api.shopnexus.id.vn; EMAIL=$1 OUT=$2; CL=/home/beanbocchi/shopnexus/tmp/cl.sh
POD=$(sh $CL "kubectl -n shopnexus-dev get pods --no-headers -o custom-columns=:metadata.name | grep '^server-[0-9a-f]*-' | head -1")
since=$(date -u +%Y-%m-%dT%H:%M:%SZ)
ch=$(curl -sf -X POST "$API/v1/auth/email-codes" -H 'content-type: application/json' -H "Idempotency-Key: $(uuidgen)" -d "{\"email\":\"$EMAIL\"}" | jq -r .challenge_id)
sleep 4
code=$(sh $CL "kubectl -n shopnexus-dev logs $POD --since-time=$since" | grep "\"to\":\"$EMAIL\"" | tail -1 | sed -n 's/.*: \([0-9]\{6\}\).*/\1/p')
umask 077
curl -sf -X POST "$API/v1/auth/sign-in" -H 'content-type: application/json' -H "Idempotency-Key: $(uuidgen)" \
  -d "{\"email_code\":{\"challenge_id\":\"$ch\",\"code\":\"$code\"},\"device_name\":\"Chrome trên Linux\"}" > "$OUT"
jq -r '.account.id // .account // keys' "$OUT" | head -3
