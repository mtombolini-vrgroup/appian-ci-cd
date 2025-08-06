#!/bin/bash

# Script que obtiene un token OAuth 2.0 (grant_type=client_credentials) desde Appian
# Requiere las siguientes variables de entorno:
# - OAUTH_CLIENT_ID
# - OAUTH_CLIENT_SECRET
# - OAUTH_TOKEN_URL

set -e

# Validar variables requeridas
if [[ -z "$OAUTH_CLIENT_ID" || -z "$OAUTH_CLIENT_SECRET" || -z "$OAUTH_TOKEN_URL" ]]; then
  echo "❌ Faltan variables de autenticación OAuth."
  exit 1
fi

# Solicitar el token
echo "🔐 Obteniendo token OAuth 2.0…" >&2
ACCESS_TOKEN=$(curl -s -X POST "$OAUTH_TOKEN_URL" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "grant_type=client_credentials&client_id=$OAUTH_CLIENT_ID&client_secret=$OAUTH_CLIENT_SECRET" | jq -r '.access_token')

if [[ -z "$ACCESS_TOKEN" || "$ACCESS_TOKEN" == "null" ]]; then
  echo "❌ No se pudo obtener el token. Verifica credenciales."
  exit 1
fi

export ACCESS_TOKEN