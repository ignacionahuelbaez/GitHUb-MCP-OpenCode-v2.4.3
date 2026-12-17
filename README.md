# GitHub MCP Server en OpenCode v2.4.3+

> **Configuración en 2 minutos** — Conecta OpenCode a GitHub sin secretos en el código.

---

## ⚡ Inicio Rápido (3 opciones)

### Opción A: Script automatizado (recomendado)
```bash
git clone https://github.com/ignacionahuelbaez/GitHUb-MCP-OpenCode-v2.4.3.git
cd GitHUb-MCP-OpenCode-v2.4.3
./setup.sh          # Te pide el token de forma segura (no queda en historial)
```

### Opción B: Prompt para agentes (copia/pega)
Copiar el contenido de [`AGENT_PROMPT.md`](AGENT_PROMPT.md) y pegarlo en tu agente (OpenCode, Claude, Cursor, Cline, etc.). El agente hará todo automáticamente.

### Opción C: Manual (3 pasos)
Ver [Pasos manuales](#-pasos-manuales-3-pasos) abajo.

---

## 🔑 Cómo obtener tu GitHub Personal Access Token (PAT)

**Necesario para que funcione.** Tienes dos opciones:

### Opción 1: Fine-grained PAT (recomendado, más seguro)
1. Ve a: https://github.com/settings/personal-access-tokens/new
2. **Token name**: `opencode-mcp`
3. **Expiration**: 90 days (o la que prefieras)
4. **Repository access**: `Only select repositories` → elige tus repos
5. **Permissions** (Repository permissions):
   - `Contents` → Read & write
   - `Issues` → Read & write
   - `Pull requests` → Read & write
   - `Metadata` → Read (se marca solo)
6. Click **Generate token**
7. **Copia el token** (empieza con `github_pat_` — **no lo pierdas, no se vuelve a ver**)

### Opción 2: Classic PAT (más simple, más permisos)
1. Ve a: https://github.com/settings/tokens/new (classic)
2. **Note**: `opencode-mcp`
3. **Expiration**: 90 days
4. **Scopes** (marca estos):
   - ✅ `repo` (Full control of private repositories)
   - ✅ `read:org` (Read org and team membership)
   - ✅ `workflow` (Update GitHub Action workflows)
   - ✅ `gist` (Create gists)
5. Click **Generate token**
6. **Copia el token** (empieza con `ghp_` — **no lo pierdas**)

> **¿Cuál elegir?** Fine-grained es más seguro (menos permisos). Classic es más rápido de crear. Ambos funcionan.

---

## 🛠️ Pasos Manuales (3 pasos)

### 1. Crear archivo de entorno (una sola vez)
```bash
mkdir -p ~/.config/opencode

# Opción interactiva (segura - token no queda en historial):
read -rsp "Pega tu GitHub PAT aquí: " TOKEN && echo
echo "GITHUB_PERSONAL_ACCESS_TOKEN=$TOKEN" > ~/.config/opencode/.env
chmod 600 ~/.config/opencode/.env
```

### 2. Verificar/actualizar configuración OpenCode
```bash
# Si no existe el archivo, créalo:
cat > ~/.config/opencode/opencode.jsonc <<'EOF'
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

# Si YA existe, edita solo el bloque "github" dentro de mcp.servers
# nano ~/.config/opencode/opencode.jsonc
```

### 3. Reiniciar y verificar
```bash
opencode service restart
sleep 2
opencode mcp list
# Debe mostrar:  ✓ github  connected
```

---

## ✅ Verificación Rápida

```bash
# Estado del servidor
opencode mcp list

# Probar que funciona (en una sesión OpenCode):
# "Usa la herramienta github para listar mis repositorios"
```

---

## 🔒 Seguridad (Importante)

| Qué NO hacer | Qué SÍ hacer |
|--------------|--------------|
| ❌ Poner el token en `opencode.jsonc` | ✅ Usar `{env:GITHUB_PERSONAL_ACCESS_TOKEN}` en el config |
| ❌ Commitear `.env` a git | ✅ El `.gitignore` ya excluye `.env` y `.env.*` |
| ❌ Compartir tu token | ✅ Cada usuario genera el suyo |
| ❌ Usar token sin expiry | ✅ Pon expiración (90 días recomendado) |

---

## 📂 Archivos del Repo

| Archivo | Para qué sirve |
|---------|----------------|
| `README.md` | Esta guía |
| `AGENT_PROMPT.md` | Prompt listo para copiar/pegar en tu agente |
| `setup.sh` | Script interactivo (te pide token, configura todo) |
| `opencode.jsonc` | Configuración base de referencia |
| `.env.example` | Plantilla vacía |
| `.gitignore` | Protege `.env` |

---

## 🐛 Troubleshooting

| Error | Solución |
|-------|----------|
| `npm error 404 @github/github-mcp-server` | Usaste config antigua. Este repo usa servidor **remoto oficial** (URL arriba). |
| `Authorization header is badly formatted` | El servicio no vio el `.env`. Ejecuta: `opencode service restart && opencode mcp list` |
| `401 Unauthorized` | Token inválido/expirado. Genera uno nuevo en GitHub Settings → Tokens. |
| `github failed: Connection refused` | OpenCode no está corriendo. `opencode service restart` |
| No aparecen herramientas `github_*` | Config no cargada. Reinicia servicio y verifica `opencode.jsonc`. |

---

## 🤖 Para Agentes (Prompt Ideal)

El archivo [`AGENT_PROMPT.md`](AGENT_PROMPT.md) contiene un prompt **completo y listo para usar**. Instrucciones:

1. Abre `AGENT_PROMPT.md`
2. Copia TODO el contenido del bloque de código (entre \`\`\`)
3. Pégalo en tu agente (OpenCode, Claude Code, Cursor, Cline, etc.)
4. El agente te pedirá tu token y configurará todo automáticamente

---

## 📋 Requisitos

- OpenCode v2.4.3+ (`opencode --version`)
- GitHub PAT válido (ver arriba)
- Linux/macOS/WSL (tested en Fedora, Ubuntu, Debian, Arch)

---

## 📄 Licencia

MIT — Libre para uso personal, comercial y educativo.

> Este repo da **plantillas y automatización**. Tu **PAT es tuyo** y nunca se sube a git.