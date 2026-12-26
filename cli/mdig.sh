#!/usr/bin/env bash
# Concurrent DNS and DoH A/AAAA lookup with answer-set grouping
# Usage: mdig [-m dns|doh|all] [-t 3] <domain>
set -euo pipefail

MODE="dns"
TIMEOUT=3
DOMAIN=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    -m | --mode)
      MODE="$2"
      shift 2
      ;;
    -t | --timeout)
      TIMEOUT="$2"
      shift 2
      ;;
    --)
      shift
      DOMAIN="${1:-}"
      break
      ;;
    *)
      DOMAIN="$1"
      shift
      ;;
  esac
done

[[ -n "$DOMAIN" ]] || {
  printf "Usage: mdig [-m dns|doh|all] [-t 3] <domain>\n" >&2
  exit 2
}

SERVERS=(
  "Google|8.8.8.8|https://dns.google/resolve"
  "Cloudflare|1.1.1.1|https://cloudflare-dns.com/dns-query"
  "Hinet 1|168.95.1.1|-"
  "Hinet 2|168.95.192.1|-"
  "Quad 101|101.101.101.101|https://dns.twnic.tw/dns-query"
  "System|-|-"
)

TMP_DIR="$(mktemp -d -t mdig.XXXXXX)"
cleanup() {
  rm -rf "${TMP_DIR:?}"
}
trap cleanup EXIT INT TERM

query_dns() {
  local idx="$1" name="$2" ip="$3" rtype="$4"
  local raw="" status="" ms="" ips="" key="" sort_ms="999999" display_ms=""
  local -a args=(+noall +comments +answer +stats +tries=1 "+time=${TIMEOUT}")

  if [[ "$ip" != "-" ]]; then
    args+=("@${ip}")
  fi
  args+=(-q "$DOMAIN" -t "$rtype")

  if raw="$(dig "${args[@]}" 2>/dev/null)"; then
    status="$(awk '/->>HEADER<<-/{for(i=1;i<=NF;i++) if($i=="status:") {gsub(/,/, "", $(i+1)); print $(i+1); exit}}' <<<"$raw")"
    ms="$(awk '/^;; Query time:/{print $4; exit}' <<<"$raw")"
    ips="$(awk -v t="$rtype" '!/^;/ && $4 == t {print $5}' <<<"$raw" | sort -u | paste -sd ',' -)"
  fi

  if [[ -z "$status" ]]; then
    key="[${rtype} timeout]"
  elif [[ "$status" != "NOERROR" ]]; then
    key="[${rtype} ${status}]"
  elif [[ -z "$ips" ]]; then
    key="[no ${rtype} record]"
  else
    key="$ips"
  fi

  if [[ -n "$ms" ]]; then
    sort_ms="$ms"
    display_ms="${ms} ms"
  fi

  printf '%s|%s|%s|%s|%s\n' "$key" "$sort_ms" "$name" "$ip" "$display_ms" >"${TMP_DIR}/dns_${rtype}_${idx}"
}

query_doh() {
  local idx="$1" name="$2" endpoint="$3" rtype="$4"
  local body="${TMP_DIR}/doh_body_${rtype}_${idx}"
  local meta="" http_code="" time_s="" status="" count=0 i=0 t="" d=""
  local qtype=1 ips="" key="" sort_ms="999999" display_ms=""

  if [[ "$rtype" == "AAAA" ]]; then
    qtype=28
  fi

  if meta="$(curl -sS --max-time "$TIMEOUT" --max-filesize 65536 \
    -H 'Accept: application/dns-json' \
    -o "$body" \
    -w '%{http_code} %{time_total}' \
    "${endpoint}?name=${DOMAIN}&type=${rtype}" 2>/dev/null)"; then
    http_code="${meta%% *}"
    time_s="${meta#* }"
    if [[ "$http_code" =~ ^2[0-9][0-9]$ ]] && status="$(plutil -extract Status raw -o - "$body" 2>/dev/null)"; then
      sort_ms="$(awk -v s="$time_s" 'BEGIN { printf "%.2f", s * 1000 }')"
      display_ms="${sort_ms} ms"
      if [[ "$status" == "0" ]]; then
        count="$(plutil -extract Answer raw -o - "$body" 2>/dev/null || echo 0)"
        if [[ "$count" =~ ^[0-9]+$ && "$count" -gt 0 ]]; then
          ips="$(
            while [[ "$i" -lt "$count" ]]; do
              t="$(plutil -extract "Answer.${i}.type" raw -o - "$body" 2>/dev/null || true)"
              if [[ "$t" == "$qtype" ]]; then
                d="$(plutil -extract "Answer.${i}.data" raw -o - "$body" 2>/dev/null || true)"
                if [[ -n "$d" ]]; then
                  printf '%s\n' "$d"
                fi
              fi
              i=$((i + 1))
            done | sort -u | paste -sd ',' -
          )"
        fi
      fi
    fi
  fi

  if [[ -z "$http_code" || "$http_code" == "000" ]]; then
    key="[${rtype} timeout]"
  elif [[ -z "$status" ]]; then
    key="[${rtype} http=${http_code}]"
  elif [[ "$status" != "0" ]]; then
    key="[${rtype} status=${status}]"
  elif [[ -z "$ips" ]]; then
    key="[no ${rtype} record]"
  else
    key="$ips"
  fi

  printf '%s|%s|%s|%s|%s\n' "$key" "$sort_ms" "$name" "$endpoint" "$display_ms" >"${TMP_DIR}/doh_${rtype}_${idx}"
}

run_mode() {
  local mode="$1"
  local i name ip endpoint
  local -a pids=()

  for i in "${!SERVERS[@]}"; do
    IFS='|' read -r name ip endpoint <<<"${SERVERS[$i]}"
    if [[ "$mode" == "dns" ]]; then
      query_dns "$i" "$name" "$ip" "A" &
      pids+=("$!")
      query_dns "$i" "$name" "$ip" "AAAA" &
      pids+=("$!")
    elif [[ "$mode" == "doh" && "$endpoint" != "-" ]]; then
      query_doh "$i" "$name" "$endpoint" "A" &
      pids+=("$!")
      query_doh "$i" "$name" "$endpoint" "AAAA" &
      pids+=("$!")
    fi
  done

  if [[ ${#pids[@]} -gt 0 ]]; then
    wait "${pids[@]}" || true
  fi
}

render_section() {
  local mode="$1" rtype="$2" title="$3"
  local -a files=() group_keys=() group_rows=() ips=()
  local f key sort_ms name target display_ms
  local gi found idx ip

  shopt -s nullglob
  files=("${TMP_DIR}/${mode}_${rtype}_"*)
  shopt -u nullglob
  [[ ${#files[@]} -gt 0 ]] || return 0

  for f in "${files[@]}"; do
    IFS='|' read -r key sort_ms name target display_ms <"$f"
    found=-1
    if [[ ${#group_keys[@]} -gt 0 ]]; then
      for gi in "${!group_keys[@]}"; do
        if [[ "${group_keys[$gi]}" == "$key" ]]; then
          found="$gi"
          break
        fi
      done
    fi
    if [[ "$found" -eq -1 ]]; then
      group_keys+=("$key")
      group_rows+=("${sort_ms}|${name}|${target}|${display_ms}")
    else
      group_rows[found]+=$'\n'"${sort_ms}|${name}|${target}|${display_ms}"
    fi
  done

  printf '== %s ==\n' "$title"
  for idx in "${!group_keys[@]}"; do
    key="${group_keys[$idx]}"
    if [[ "$key" == \[* ]]; then
      printf '%s\n' "$key"
    else
      IFS=',' read -ra ips <<<"$key"
      for ip in "${ips[@]}"; do
        printf '%s\n' "$ip"
      done
    fi

    while IFS='|' read -r _ name target display_ms; do
      if [[ "$target" != "-" && -n "$target" ]]; then
        if [[ -n "$display_ms" ]]; then
          printf '  - %s (%s) [%s]\n' "$name" "$target" "$display_ms"
        else
          printf '  - %s (%s)\n' "$name" "$target"
        fi
      else
        if [[ -n "$display_ms" ]]; then
          printf '  - %s [%s]\n' "$name" "$display_ms"
        else
          printf '  - %s\n' "$name"
        fi
      fi
    done < <(printf '%s\n' "${group_rows[$idx]}" | sort -t '|' -k1,1n)
    printf '\n'
  done
}

case "$MODE" in
  dns)
    run_mode "dns"
    render_section "dns" "A" "A Records (DNS)"
    render_section "dns" "AAAA" "AAAA Records (DNS)"
    ;;
  doh)
    run_mode "doh"
    render_section "doh" "A" "A Records (DoH)"
    render_section "doh" "AAAA" "AAAA Records (DoH)"
    ;;
  all)
    run_mode "dns" &
    run_mode "doh" &
    wait || true
    render_section "dns" "A" "A Records (DNS)"
    render_section "dns" "AAAA" "AAAA Records (DNS)"
    render_section "doh" "A" "A Records (DoH)"
    render_section "doh" "AAAA" "AAAA Records (DoH)"
    ;;
  *)
    printf "Invalid mode: %s (expected: dns, doh, all)\n" "$MODE" >&2
    exit 2
    ;;
esac
