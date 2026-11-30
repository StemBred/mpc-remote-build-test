#!/bin/sh
# fetch.sh URL OUTFILE  - HTTPS download on the MPC Sample with only BusyBox + OpenSSL.
# Goes through an HTTP CONNECT proxy if PROXY=host:port is set (e.g. an SSH -R tunnel to the PC).
# Verifies the server certificate against the MPC's CA bundle; follows up to 5 redirects.
url=$1; out=$2; CA=/etc/ssl/certs/ca-certificates.crt
for hop in 1 2 3 4 5; do
  rest=${url#https://}; host=${rest%%/*}; path=/${rest#*/}
  P=""; [ -n "$PROXY" ] && P="-proxy $PROXY"
  printf 'GET %s HTTP/1.0\r\nHost: %s\r\nUser-Agent: mpc-sample-fetch\r\nAccept: */*\r\n\r\n' "$path" "$host" |
    openssl s_client -quiet $P -connect "$host:443" -servername "$host" -verify_return_error -CAfile $CA 2>"$out.tls" > "$out.raw" || { echo "TLS FAIL: $(tail -n 2 "$out.tls")"; exit 2; }
  n=0; status=""; loc=""
  while IFS= read -r line; do
    n=$((n + ${#line} + 1)); line=${line%$(printf '\r')}
    [ -z "$status" ] && status=$line
    case "$line" in [Ll]ocation:*) loc=${line#*: };; "") break;; esac
  done < "$out.raw"
  code=$(echo "$status" | cut -d' ' -f2)
  case $code in
    200) tail -c +$((n + 1)) "$out.raw" > "$out"; rm -f "$out.raw" "$out.tls"; exit 0;;
    301|302|303|307|308) url=$loc;;
    *) echo "HTTP $status"; exit 3;;
  esac
done
echo "too many redirects"; exit 4
