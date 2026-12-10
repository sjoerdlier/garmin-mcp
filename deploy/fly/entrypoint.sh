#!/bin/sh
# Seed the Garmin token store on the persistent volume from the
# GARMIN_TOKENS_B64 secret, then start the MCP server.
#
# The library refreshes tokens itself and writes them back to $GARMINTOKENS,
# so the volume copy is the live one. It is only overwritten when the secret
# changes (new garmin-mcp-auth run), detected by a hash of the secret.
set -eu

TOKEN_DIR="${GARMINTOKENS:-/data/garminconnect}"
TOKEN_FILE="$TOKEN_DIR/garmin_tokens.json"
HASH_FILE="$TOKEN_DIR/.seed_sha256"

mkdir -p "$TOKEN_DIR"
chmod 700 "$TOKEN_DIR"

if [ -n "${GARMIN_TOKENS_B64:-}" ]; then
    new_hash=$(printf '%s' "$GARMIN_TOKENS_B64" | sha256sum | cut -d' ' -f1)
    old_hash=$(cat "$HASH_FILE" 2>/dev/null || true)
    if [ ! -s "$TOKEN_FILE" ] || [ "$new_hash" != "$old_hash" ]; then
        umask 077
        printf '%s' "$GARMIN_TOKENS_B64" | base64 -d > "$TOKEN_FILE.tmp"
        mv "$TOKEN_FILE.tmp" "$TOKEN_FILE"
        printf '%s' "$new_hash" > "$HASH_FILE"
        echo "entrypoint: Garmin tokens seeded from secret" >&2
    else
        echo "entrypoint: keeping refreshed Garmin tokens on volume" >&2
    fi
fi
# Do not hand the raw secret to the server process.
unset GARMIN_TOKENS_B64

exec garmin-mcp "$@"
