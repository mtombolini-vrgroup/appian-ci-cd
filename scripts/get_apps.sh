#!/bin/bash

##############################################################################
# Script: get_apps.sh
# ---------------------------------------------------------------------------
# Consulta el endpoint de Appian para obtener información de aplicaciones.
#
# REQUISITOS:
#   - Variables de entorno: OAUTH_CLIENT_ID, OAUTH_CLIENT_SECRET, OAUTH_TOKEN_URL, APPIAN_URL
#   - Dependencia: jq (para parsear JSON)
#
# USO:
#   ./get_apps.sh <APP_UUID> [MODO]
#
#   <APP_UUID>  (opcional) UUID de la app a consultar. Si se omite, consulta todas las apps.
#   [MODO]      (opcional) Modo de salida. Puede ser:
#                 - nombre : imprime solo el nombre de la app (sin espacios)
#                 - json   : imprime el JSON completo retornado por el endpoint
#                 - (vacío o cualquier otro valor): imprime solo el UUID (default)
#
# EJEMPLOS:
#   ./get_apps.sh "abcd-1234"         # Solo imprime el UUID de la app
#   ./get_apps.sh "abcd-1234" nombre  # Solo imprime el nombre real de la app (sin espacios)
#   ./get_apps.sh "abcd-1234" json    # Imprime el JSON crudo completo
#
# SALIDA:
#   - Solo imprime por STDOUT el valor solicitado (UUID, nombre, JSON).
#   - Los mensajes de debug y logs se imprimen por STDERR.
##############################################################################

set -e

# Recibe como argumentos el UUID de la app (puede ser vacío) y el modo de salida (opcional)
APP_UUID="$1"
MODO="$2"

# Cargar token OAuth desde el script auth.sh
source "$(dirname "$0")/auth.sh"

# Construir la query según si se recibe un UUID
if [[ -n "$APP_UUID" ]]; then
  QUERY="?uuid=$APP_UUID"
else
  QUERY=""
fi

# Llamar al endpoint de Appian para obtener apps
echo "📡 Consultando apps desde Appian…" >&2
RESPONSE=$(curl -s -X GET \
  -H "Authorization: Bearer $ACCESS_TOKEN" \
  "${APPIAN_URL}webapi/apps$QUERY")

echo "DEBUG - RESPONSE:" >&2
echo "$RESPONSE" >&2

# Imprimir resultado según el modo solicitado
if [[ "$MODO" == "nombre" ]]; then
  # Imprime solo el nombre real de la primera app
  NOMBRE=$(echo "$RESPONSE" | jq -r 'try .[0].nombre // empty' | tr -d '[:space:]')
  if [[ -n "$NOMBRE" ]]; then
    echo -n "$NOMBRE"
  fi
elif [[ "$MODO" == "json" ]]; then
  # Imprime el JSON crudo completo
  echo "$RESPONSE"
else
  # Comportamiento por defecto: imprimir UUID de la primera app
  MATCHING_UUID=$(echo "$RESPONSE" | jq -r 'try .[0].uuid // empty')
  UUID_CLEAN=$(echo "$MATCHING_UUID" | tr -d '[:space:]')
  if [[ -n "$UUID_CLEAN" ]]; then
    echo -n "$UUID_CLEAN"
  fi
fi

exit 0