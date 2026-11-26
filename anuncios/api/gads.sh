#!/bin/bash
# gads.sh — consultas/operações na Google Ads API v26
# Credenciais: cofre pessoal ~/.config/credenciais/pessoal/ (arquivos 600).
# Fallback legado: $HOME/.env com chaves GADS_* (se o cofre nao existir).
# Desde 09/09/2026 o header developer-token e ignorado pela API — nao enviar.
API=v26
COFRE="${HOME}/.config/credenciais/pessoal"
ENV="${HOME}/.env"

gev() { grep -E "^$1=" "$ENV" | head -1 | cut -d'=' -f2- | tr -d '"'"'"'"' | tr -d '\r'; }

at() {
  if [ -r "$COFRE/google-ads-token.sh" ]; then
    sh "$COFRE/google-ads-token.sh" |
      python -c 'import sys,json; print(json.load(sys.stdin).get("access_token",""))'
    return
  fi
  local CID CSEC RT
  CID=$(gev GADS_CLIENT_ID)
  CSEC=$(gev GADS_CLIENT_SECRET)
  RT=$(gev GADS_REFRESH_TOKEN)
  curl -s https://oauth2.googleapis.com/token \
    -d "client_id=$CID" \
    -d "client_secret=$CSEC" \
    -d "refresh_token=$RT" \
    -d grant_type=refresh_token |
    grep -o '"access_token": "[^"]*"' | cut -d'"' -f4
}

case "${1:-}" in
  token) at ;;
  contas)
    curl -s "https://googleads.googleapis.com/$API/customers:listAccessibleCustomers" \
      -H "Authorization: Bearer $(at)" ;;
  gaql)
    CUST=$2
    QUERY=$3
    LOGIN=${LOGIN_CUST:-$CUST}
    curl -s -X POST "https://googleads.googleapis.com/$API/customers/$CUST/googleAds:search" \
      -H "Authorization: Bearer $(at)" \
      -H "login-customer-id: $LOGIN" \
      -H "Content-Type: application/json" \
      -d "$(printf '{"query":"%s"}' "$QUERY")" ;;
  *)
    echo "uso: gads.sh token | contas | gaql <customer_id> <GAQL>" ;;
esac
