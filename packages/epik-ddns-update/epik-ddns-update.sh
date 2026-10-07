set -euo pipefail

API="https://usersapiv2.epik.com/v2/ddns/set-ddns"

ZONE="${EPIK_ZONE:?EPIK_ZONE must be set}"
HOST="${EPIK_HOST:?EPIK_HOST must be set}"

FQDN="${HOST}.${ZONE}"

# Epik's DDNS API normally wants the relative hostname enrolled for DDNS.
DDNS_HOSTNAME="${EPIK_DDNS_HOSTNAME:-$HOST}"

STATE_FILE="${EPIK_STATE_FILE:-/var/lib/epik-ddns/last-ip}"

if [[ -n "${EPIK_SIGNATURE_FILE:-}" ]]; then
    SIG_FILE="$EPIK_SIGNATURE_FILE"
elif [[ -n "${CREDENTIALS_DIRECTORY:-}" ]]; then
    SIG_FILE="$CREDENTIALS_DIRECTORY/epik-signature"
else
    SIG_FILE="/etc/epik-ddns/signature"
fi

valid_ipv4() {
    local ip=$1 octet
    local -a octets

    [[ "$ip" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]] || return 1

    IFS=. read -r -a octets <<<"$ip"

    for octet in "${octets[@]}"; do
        ((10#$octet <= 255)) || return 1
    done
}

if [[ ! -r "$SIG_FILE" ]]; then
    echo "Cannot read Epik signature file: $SIG_FILE" >&2
    exit 1
fi

SIG="$(<"$SIG_FILE")"
SIG="${SIG%$'\r'}"

if [[ -z "$SIG" || "$SIG" == *$'\n'* ]]; then
    echo "Epik signature must contain exactly one non-empty line." >&2
    exit 1
fi

if [[ ! "$SIG" =~ ^[A-Za-z0-9._~-]+$ ]]; then
    echo "Epik signature contains unexpected characters." >&2
    exit 1
fi

# Determine our current public IPv4 address. This value is used only to
# determine whether an update is necessary; Epik independently determines
# the address to publish from the DDNS request.
CURRENT_IP="$(
    curl \
        --silent \
        --show-error \
        --fail \
        --ipv4 \
        --connect-timeout 5 \
        --max-time 15 \
        https://api.ipify.org
)"

if ! valid_ipv4 "$CURRENT_IP"; then
    echo "Public-IP service returned invalid IPv4: $CURRENT_IP" >&2
    exit 1
fi

if [[ -r "$STATE_FILE" ]]; then
    LAST_IP="$(<"$STATE_FILE")"

    if [[ "$LAST_IP" == "$CURRENT_IP" ]]; then
        exit 0
    fi
else
    LAST_IP="<none>"
fi

echo "Public IPv4 changed: $LAST_IP -> $CURRENT_IP"
echo "Updating $FQDN through Epik DDNS"

PAYLOAD="$(
    jq -nc \
        --arg hostname "$DDNS_HOSTNAME" \
        '{
            hostname: $hostname
        }'
)"

# Supply the API signature to curl through stdin rather than argv or the
# environment. Epik expects SIGNATURE as an encoded URL query parameter.
api_curl() {
    printf \
        'url = "%s"\nurl-query = "SIGNATURE=%s"\n' \
        "$API" "$SIG" |
        curl \
            --disable \
            --config - \
            --silent \
            --show-error \
            --fail-with-body \
            --ipv4 \
            --connect-timeout 10 \
            --max-time 30 \
            "$@"
}

API_RESPONSE=""

if ! API_RESPONSE="$(
    api_curl \
        --request POST \
        --header 'Content-Type: application/json' \
        --data-binary "$PAYLOAD"
)"; then
    API_RESPONSE="${API_RESPONSE//$SIG/<redacted>}"

    echo "Epik DDNS request failed." >&2

    if [[ -n "$API_RESPONSE" ]]; then
        echo "Response:" >&2
        printf '%s\n' "$API_RESPONSE" >&2
    fi

    exit 1
fi

if ! API_CODE="$(
    jq -er '.code | tonumber' <<<"$API_RESPONSE" 2>/dev/null
)"; then
    API_RESPONSE="${API_RESPONSE//$SIG/<redacted>}"

    echo "Unexpected response from Epik:" >&2
    printf '%s\n' "$API_RESPONSE" >&2
    exit 1
fi

case "$API_CODE" in
    0|1000)
        ;;
    *)
        API_RESPONSE="${API_RESPONSE//$SIG/<redacted>}"

        echo "Epik reported an unsuccessful DDNS update:" >&2
        printf '%s\n' "$API_RESPONSE" >&2
        exit 1
        ;;
esac

# Record the address only after Epik has accepted the update. Use an atomic
# rename so an interrupted write cannot leave a partial state file.
printf '%s\n' "$CURRENT_IP" > "${STATE_FILE}.tmp"
mv "${STATE_FILE}.tmp" "$STATE_FILE"

MESSAGE="$(jq -r '.message // empty' <<<"$API_RESPONSE")"

echo "Epik DDNS update successful: $FQDN -> $CURRENT_IP"

if [[ -n "$MESSAGE" ]]; then
    echo "Epik: $MESSAGE"
fi
