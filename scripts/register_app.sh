#!/bin/bash

# Este script registra una aplicación en Appian mediante la Web API `new_app` usando autenticación OAuth 2.0.
# Requiere las siguientes variables de entorno:
# - OAUTH_CLIENT_ID: ID del cliente OAuth (GitHub Secret)
# - OAUTH_CLIENT_SECRET: Secreto del cliente OAuth (GitHub Secret)
# - OAUTH_TOKEN_URL: Endpoint para obtener el token (GitHub Secret)
# - APPIAN_URL: URL base de Appian, debe terminar en /suite/ (GitHub Variable)
# - APP_UUID: UUID de la aplicación
# - APP_NOMBRE: Nombre legible de la aplicación

set -e

# Validación de variables
if [[ -z "$OAUTH_CLIENT_ID" || -z "$OAUTH_CLIENT_SECRET" || -z "$OAUTH_TOKEN_URL" || -z "$APPIAN_URL" ]]; then
  echo "❌ Faltan variables requeridas. Asegúrate de definir OAUTH_CLIENT_ID, OAUTH_CLIENT_SECRET, OAUTH_TOKEN_URL y APPIAN_URL."
  exit 1
fi

if [[ -z "$1" || -z "$2" ]]; then
  echo "❌ Uso: $0 <APP_UUID> <APP_NOMBRE>"
  exit 1
fi

APP_UUID="$1"
APP_NOMBRE="$2"

# Cargar token desde auth.sh
source "$(dirname "$0")/auth.sh"

# Construir payload JSON
JSON_PAYLOAD=$(jq -n \
  --arg uuid "$APP_UUID" \
  --arg nombre "$APP_NOMBRE" \
  '{uuid: $uuid, nombre: $nombre}')

# Ejecutar llamada a Appian
echo "📡 Registrando aplicación en Appian con token OAuth…"
RESPONSE=$(curl -s -w "\n%{http_code}" -X POST \
  -H "Authorization: Bearer $ACCESS_TOKEN" \
  -H "Content-Type: application/json" \
  -d "$JSON_PAYLOAD" \
  "${APPIAN_URL}webapi/new_app")

HTTP_BODY=$(echo "$RESPONSE" | sed '$d')
HTTP_STATUS=$(echo "$RESPONSE" | tail -n1)

echo "📬 Código de respuesta: $HTTP_STATUS"
echo "📦 Cuerpo de respuesta:"
echo "$HTTP_BODY"

if [[ "$HTTP_STATUS" == "200" || "$HTTP_STATUS" == "201" ]]; then
  echo "✅ Aplicación registrada correctamente."
else
  echo "❌ Fallo al registrar la aplicación. Código: $HTTP_STATUS"
  exit 1
fi