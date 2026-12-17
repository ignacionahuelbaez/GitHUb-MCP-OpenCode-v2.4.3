# GitHub MCP Server para OpenCode v2.4.3+

> **Configuración en 1 click**: Abre este repo → Copia el prompt → Pégalo en tu agente → Listo.

---

## 🚀 Úsalo ahora

### Para cualquier agente (OpenCode, Claude, Cursor, Cline, etc.)

1. Abre **[`AGENT_PROMPT.md`](AGENT_PROMPT.md)**
2. Copia **TODO** el contenido del bloque de código (entre \`\`\`)
3. Pégalo en tu agente
4. El agente te pedirá tu token y configurará todo automáticamente

---

## ⚡ Alternativa: Script interactivo

```bash
git clone https://github.com/ignacionahuelbaez/GitHUb-MCP-OpenCode-v2.4.3.git
cd GitHUb-MCP-OpenCode-v2.4.3
./setup.sh
```

---

## 🔑 ¿No tienes token? El agente te explicará cómo obtenerlo

Cuando el agente te pida el **GitHub Personal Access Token**, te dará estas instrucciones:

> **Fine-grained (recomendado):**
> 1. Ve a: https://github.com/settings/personal-access-tokens/new
> 2. Nombre: `opencode-mcp` • Expiración: 90 días
> 3. Repository access: "Only select repositories" → elige los tuyos
> 4. Permisos: Contents (R/W), Issues (R/W), Pull requests (R/W), Metadata (R)
> 5. **Generate token** → Copia (empieza con `github_pat_`)
>
> **Classic (más rápido):**
> 1. Ve a: https://github.com/settings/tokens/new
> 2. Scopes: `repo`, `read:org`, `workflow`, `gist`
> 3. **Generate token** → Copia (empieza con `ghp_`)

---

## ✅ Qué hace el agente por ti

| Paso | Acción |
|------|--------|
| 1 | Crea `~/.config/opencode/.env` con permisos 600 (pide token oculto) |
| 2 | Configura `~/.config/opencode/opencode.jsonc` con servidor remoto oficial |
| 3 | Protege `.env` en `~/.config/opencode/.gitignore` |
| 4 | Reinicia servicio OpenCode y verifica `✓ github connected` |

---

## 🐛 Si algo falla

El agente te dirá qué hacer. Errores comunes:

| Error | Qué hacer |
|-------|-----------|
| `Authorization header badly formatted` | El agente reiniciará el servicio: `opencode service restart` |
| `401 Unauthorized` | Token inválido → genera uno nuevo en GitHub y díselo al agente |
| `npm error 404 @github/github-mcp-server` | Config antigua → el agente usa la URL oficial remota |

---

## 📂 Archivos del repo

| Archivo | Qué es |
|---------|--------|
| `AGENT_PROMPT.md` | **El prompt que copias/pegas** (úsalo) |
| `setup.sh` | Script alternativo si prefieres terminal |
| `opencode.jsonc` | Config base de referencia |
| `.env.example` | Plantilla vacía |
| `.gitignore` | Protege `.env` |

---

## 🔒 Seguridad

- Tu token **nunca** se guarda en el repo ni en `opencode.jsonc`
- Se usa `{env:GITHUB_PERSONAL_ACCESS_TOKEN}` (OpenCode lo resuelve al iniciar)
- `.env` con permisos `600` y en `.gitignore`
- MIT License — libre para todo

---

**¿Listo?** → Abre [`AGENT_PROMPT.md`](AGENT_PROMPT.md) y copia el prompt.