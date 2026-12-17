#!/usr/bin/env bash
# setup.sh — Configura GitHub MCP en OpenCode v2.4.3+
# Uso: ./setup.sh          (modo interactivo, seguro)
#      ./setup.sh --help   (ayuda)

set -euo pipefail

# Colores
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log() { echo -e "${BLUE}[INFO]${NC} $*"; }
ok() { echo -e "${GREEN}[OK]${NC} $*"; }
warn() { echo -e "${YELLOW}[AVISO]${NC} $*"; }
err() { echo -e "${RED}[ERROR]${NC} $*"; }

CONFIG_DIR="$HOME/.config/opencode"
ENV_FILE="$CONFIG_DIR/.env"
CONFIG_FILE="$CONFIG_DIR/opencode.jsonc"
GITIGNORE_FILE="$CONFIG_DIR/.gitignore"

echo
echo "╔═══════════════════════════════════════════════╗"
echo "║  GitHub MCP Server para OpenCode v2.4.3+     ║"
echo "║  Configuración automática en < 2 minutos     ║"
echo "╚═══════════════════════════════════════════════╝"
echo

# 1. Verificar OpenCode
if ! command -v opencode >/dev/null 2>&1; then
    err "OpenCode no encontrado. Instala: https://opencode.ai"
    exit 1
fi
VERSION=$(opencode --version 2>/dev/null | head -1)
ok "OpenCode detectado: $VERSION"

# 2. Crear directorio config
mkdir -p "$CONFIG_DIR"

# 3. Obtener token (input oculto)
if [[ -f "$ENV_FILE" ]] && grep -q "GITHUB_PERSONAL_ACCESS_TOKEN=" "$ENV_FILE"; then
    ok "Token ya existe en $ENV_FILE"
else
    echo
    log "Necesitas un GitHub Personal Access Token (PAT)."
    echo "  • Fine-grained (recomendado): https://github.com/settings/personal-access-tokens/new"
    echo "  • Classic: https://github.com/settings/tokens/new (scopes: repo, read:org, workflow, gist)"
    echo
    read -rsp "Pega tu PAT aquí (no se muestra): " TOKEN
    echo
    if [[ -z "$TOKEN" ]]; then
        err "Token vacío. Cancelado."
        exit 1
    fi
    # Validar formato básico
    if [[ ! "$TOKEN" =~ ^(github_pat_|ghp_) ]]; then
        warn "El token no parece un PAT de GitHub (debe empezar con github_pat_ o ghp_). Continuando..."
    fi
    printf 'GITHUB_PERSONAL_ACCESS_TOKEN=%s\n' "$TOKEN" > "$ENV_FILE"
    chmod 600 "$ENV_FILE"
    ok ".env creado con permisos 600 en $ENV_FILE"
fi

# 4. Configurar opencode.jsonc (merge seguro con jq si existe, sino fallback)
log "Configurando $CONFIG_FILE..."

GITHUB_MCP_JSON='{
  "type": "remote",
  "url": "https://api.githubcopilot.com/mcp/",
  "oauth": false,
  "headers": {
    "Authorization": "Bearer {env:GITHUB_PERSONAL_ACCESS_TOKEN}"
  }
}'

if command -v jq >/dev/null 2>&1; then
    if [[ -f "$CONFIG_FILE" ]]; then
        # Merge preservando el resto
        jq --argjson github "$GITHUB_MCP_JSON" '
          .mcp.servers.github = $github
          | if has("$schema") then . else . + {"$schema": "https://opencode.ai/config.json"} end
        ' "$CONFIG_FILE" > "$CONFIG_FILE.tmp" && mv "$CONFIG_FILE.tmp" "$CONFIG_FILE"
    else
        # Crear nuevo
        jq -n --argjson github "$GITHUB_MCP_JSON" '
          {"$schema": "https://opencode.ai/config.json", "mcp": {"servers": {"github": $github}}}
        ' > "$CONFIG_FILE"
    fi
    ok "opencode.jsonc actualizado (merge con jq)"
else
    warn "jq no instalado. Usando fallback (sobrescribe mcp.servers.github)."
    if [[ -f "$CONFIG_FILE" ]]; then
        cp "$CONFIG_FILE" "$CONFIG_FILE.backup.$(date +%s)"
    fi
    cat > "$CONFIG_FILE" <<'EOF'
{
  "$schema": "https://opencode.ai/config.json",
  "mcp": {
    "servers": {
      "github": {
        "type": "remote",
        "url": "https://api.githubcopilot.com/mcp/",
        "oauth": false,
        "headers": {
          "Authorization": "Bearer {env:GITHUB_PERSONAL_ACCESS_TOKEN}"
        }
      }
    }
  }
}
EOF
    ok "opencode.jsonc creado"
fi

# 5. Actualizar .gitignore
touch "$GITIGNORE_FILE"
for p in ".env" ".env.*"; do
    grep -qxF "$p" "$GITIGNORE_FILE" || echo "$p" >> "$GITIGNORE_FILE"
done
ok ".gitignore actualizado (.env protegido)"

# 6. Reiniciar servicio y verificar
log "Reiniciando servicio OpenCode..."
opencode service restart
sleep 2

log "Verificando conexión MCP..."
if opencode mcp list | grep -q "github.*connected"; then
    ok "✅ GitHub MCP Server CONECTADO"
    echo
    echo "╔═══════════════════════════════════════════════╗"
    echo "║  ¡LISTO! Tu agente ya puede usar GitHub      ║"
    echo "╚═══════════════════════════════════════════════╝"
    echo
    echo "Prueba en OpenCode:"
    echo '  "Usa la herramienta github para listar mis repositorios"'
    echo
    echo "Archivos modificados:"
    echo "  - $ENV_FILE (600)"
    echo "  - $CONFIG_FILE"
    echo "  - $GITIGNORE_FILE"
else
    warn "No muestra 'connected' aún. Verificando..."
    opencode mcp list
    echo
    echo "Si ves error de Authorization:"
    echo "  opencode service restart && opencode mcp list"
    echo
    echo "Si el token es inválido (401): genera uno nuevo en GitHub y vuelve a ejecutar ./setup.sh"
fi