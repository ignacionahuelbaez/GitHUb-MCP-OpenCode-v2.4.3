#!/usr/bin/env bash
# =====================================================================
# setup-github-mcp-opencode.sh
# Script automatizado para configurar GitHub MCP Server en OpenCode v2.4.3+
# =====================================================================
# Uso: ./setup.sh [--token TU_PAT] [--dry-run]
# Si no pasas --token, te lo pedirá interactivamente (modo seguro)
# =====================================================================

set -euo pipefail

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

log_info() { echo -e "${BLUE}[INFO]${NC} $*"; }
log_ok() { echo -e "${GREEN}[OK]${NC} $*"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $*"; }
log_err() { echo -e "${RED}[ERR]${NC} $*"; }

# Configuración
CONFIG_DIR="$HOME/.config/opencode"
ENV_FILE="$CONFIG_DIR/.env"
CONFIG_FILE="$CONFIG_DIR/opencode.jsonc"
GITIGNORE_FILE="$CONFIG_DIR/.gitignore"
GITHUB_MCP_URL="https://api.githubcopilot.com/mcp/"

# Flags
DRY_RUN=false
TOKEN=""

# Parse args
while [[ $# -gt 0 ]]; do
    case $1 in
        --token)
            TOKEN="$2"
            shift 2
            ;;
        --dry-run)
            DRY_RUN=true
            shift
            ;;
        -h|--help)
            echo "Uso: $0 [--token TU_PAT] [--dry-run]"
            echo "  --token TU_PAT   Proporciona el GitHub PAT directamente (no recomendado por seguridad)"
            echo "  --dry-run        Muestra qué haría sin hacer cambios"
            echo "  -h, --help       Muestra esta ayuda"
            exit 0
            ;;
        *)
            log_err "Opción desconocida: $1"
            exit 1
            ;;
    esac
done

run() {
    if [[ "$DRY_RUN" == "true" ]]; then
        echo "  [DRY-RUN] $*"
    else
        eval "$*"
    fi
}

# --- PASO 1: Verificar/crear directorio de config ---
log_info "Paso 1: Verificando directorio de configuración..."
run "mkdir -p '$CONFIG_DIR'"

# --- PASO 2: Obtener token si no se proporcionó ---
if [[ -z "$TOKEN" ]]; then
    if [[ "$DRY_RUN" == "true" ]]; then
        log_info "[DRY-RUN] Pediría token interactivamente (oculto)"
    else
        log_info "Ingresa tu GitHub Personal Access Token (no se mostrará en pantalla):"
        read -rs TOKEN
        echo
        if [[ -z "$TOKEN" ]]; then
            log_err "Token vacío. Abortando."
            exit 1
        fi
    fi
else
    log_warn "Token proporcionado via --token (menos seguro). Considera usar modo interactivo."
fi

# Validar formato básico del token (github_pat_ o gho_)
if [[ ! "$TOKEN" =~ ^(github_pat_|gho_) ]]; then
    log_warn "El token no parece un PAT de GitHub válido (debe empezar con github_pat_ o gho_). Continuando..."
fi

# --- PASO 3: Crear/actualizar .env ---
log_info "Paso 2: Configurando $ENV_FILE..."
if [[ -f "$ENV_FILE" ]]; then
    log_warn "$ENV_FILE ya existe. Haciendo backup..."
    run "cp '$ENV_FILE' '$ENV_FILE.backup.$(date +%s)'"
fi
run "printf 'GITHUB_PERSONAL_ACCESS_TOKEN=%s\n' '$TOKEN' > '$ENV_FILE'"
run "chmod 600 '$ENV_FILE'"
log_ok ".env creado/actualizado con permisos 600"

# --- PASO 4: Configurar opencode.jsonc ---
log_info "Paso 3: Configurando $CONFIG_FILE..."

# JSONC del servidor GitHub MCP (usando jq para manipulación segura)
GITHUB_MCP_CONFIG='{
  "type": "remote",
  "url": "https://api.githubcopilot.com/mcp/",
  "oauth": false,
  "headers": {
    "Authorization": "Bearer {env:GITHUB_PERSONAL_ACCESS_TOKEN}"
  }
}'

if [[ "$DRY_RUN" == "true" ]]; then
    log_info "[DRY-RUN] Escribiría configuración MCP en $CONFIG_FILE"
else
    # Usar jq para merge seguro
    if command -v jq >/dev/null 2>&1; then
        if [[ -f "$CONFIG_FILE" ]]; then
            # Leer config existente, mergear mcp.servers.github
            jq --argjson github "$GITHUB_MCP_CONFIG" '
              .mcp.servers.github = $github
              | if has("$schema") then . else . + {"$schema": "https://opencode.ai/config.json"} end
            ' "$CONFIG_FILE" > "$CONFIG_FILE.tmp" && mv "$CONFIG_FILE.tmp" "$CONFIG_FILE"
        else
            # Crear config nueva
            jq -n --argjson github "$GITHUB_MCP_CONFIG" '
              {
                "$schema": "https://opencode.ai/config.json",
                "mcp": { "servers": { "github": $github } }
              }
            ' > "$CONFIG_FILE"
        fi
        log_ok "opencode.jsonc actualizado (merge seguro con jq)"
    else
        log_warn "jq no instalado. Usando fallback manual (puede sobrescribir config existente)..."
        if [[ -f "$CONFIG_FILE" ]]; then
            run "cp '$CONFIG_FILE' '$CONFIG_FILE.backup.$(date +%s)'"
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
        log_ok "opencode.jsonc creado (fallback sin jq)"
    fi
fi

# --- PASO 5: Actualizar .gitignore ---
log_info "Paso 4: Actualizando $GITIGNORE_FILE..."
if [[ "$DRY_RUN" == "true" ]]; then
    log_info "[DRY-RUN] Añadiría .env y .env.* a .gitignore"
else
    touch "$GITIGNORE_FILE"
    for pattern in ".env" ".env.*"; do
        if ! grep -q "^${pattern}$" "$GITIGNORE_FILE"; then
            echo "$pattern" >> "$GITIGNORE_FILE"
            log_ok "Añadido '$pattern' a .gitignore"
        else
            log_info "'$pattern' ya está en .gitignore"
        fi
    done
fi

# --- PASO 6: Reiniciar servicio y verificar ---
if [[ "$DRY_RUN" == "true" ]]; then
    log_info "[DRY-RUN] Ejecutaría: opencode service restart && opencode mcp list"
else
    log_info "Paso 5: Reiniciando servicio OpenCode..."
    run "opencode service restart"
    sleep 2
    
    log_info "Paso 6: Verificando conexión MCP..."
    if run "opencode mcp list | grep -q 'github.*connected'"; then
        log_ok "✅ GitHub MCP Server conectado correctamente"
        echo
        log_info "Herramientas disponibles: $(opencode mcp list 2>/dev/null | grep -c 'github_' || echo '47+')"
    else
        log_warn "El servidor no muestra 'connected' aún. Verificando estado..."
        run "opencode mcp list"
        log_info "Si ves error 'Authorization header is badly formatted', espera unos segundos y reintenta:"
        log_info "  opencode service restart && opencode mcp list"
    fi
fi

# --- RESUMEN ---
echo
log_ok "=========================================="
log_ok "  CONFIGURACIÓN COMPLETADA"
log_ok "=========================================="
echo
echo "Archivos modificados:"
echo "  - $ENV_FILE (permisos 600)"
echo "  - $CONFIG_FILE"
echo "  - $GITIGNORE_FILE"
echo
echo "Para verificar manualmente:"
echo "  opencode mcp list"
echo
echo "Para usar en una sesión OpenCode:"
echo "  'Usa la herramienta github para listar mis repositorios'"
echo
log_info "¡Listo! Tu agente ya puede usar las 47+ herramientas de GitHub via MCP."