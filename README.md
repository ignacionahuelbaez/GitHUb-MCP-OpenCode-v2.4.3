# GitHub MCP Server en OpenCode v2.4.3+

> **Configuración completa, segura y automatizada** para integrar GitHub MCP Server con OpenCode.
> Incluye: documentación, prompt ideal para agentes, script de setup y plantillas.

---

## 🎯 Objetivo

Permitir que **cualquier usuario (o su agente IA)** configure la integración GitHub ↔ OpenCode en **menos de 2 minutos**, sin exponer secretos, usando el servidor remoto oficial de GitHub.

---

## 📦 Contenido del Repositorio

| Archivo | Descripción |
|---------|-------------|
| `README.md` | Esta documentación completa |
| `AGENT_PROMPT.md` | **Prompt ideal** para que un agente configure todo automáticamente |
| `setup.sh` | Script bash interactivo/automatizado (usa `jq` si está disponible) |
| `opencode.jsonc` | Configuración base de referencia |
| `.env.example` | Plantilla vacía para variables de entorno |
| `.gitignore` | Reglas de exclusión para secretos |

---

## ⚡ Inicio Rápido (3 opciones)

### Opción A: Script automatizado (recomendado)
```bash
# Clonar y ejecutar
git clone https://github.com/ignacionahuelbaez/GitHUb-MCP-OpenCode-v2.4.3.git
cd GitHUb-MCP-OpenCode-v2.4.3
./setup.sh          # Modo interactivo (pide token oculto)
# ./setup.sh --token TU_PAT  # Modo automatizado (CI/CD)
# ./setup.sh --dry-run       # Ver qué haría sin cambios
```

### Opción B: Prompt ideal para agentes (copia/pega)
```bash
# 1. Copia el contenido de AGENT_PROMPT.md
# 2. Pégalo en tu agente (OpenCode, Claude, Cursor, etc.)
# 3. El agente hará todo automáticamente
```

### Opción C: Manual (paso a paso)
Ver [Configuración Manual](#-configuración-manual-paso-a-paso) abajo.

---

## 🤖 Prompt Ideal para Agentes

El archivo **[`AGENT_PROMPT.md`](AGENT_PROMPT.md)** contiene un prompt **listo para copiar/pegar** en cualquier agente compatible (OpenCode, Claude Code, Cursor, Cline, etc.).

### Qué hace el prompt:
1. ✅ Crea `~/.config/opencode/.env` con permisos `600`
2. ✅ Configura `~/.config/opencode/opencode.jsonc` con el servidor remoto oficial
3. ✅ Actualiza `~/.config/opencode/.gitignore` con `.env` y `.env.*`
4. ✅ Reinicia el servicio OpenCode
5. ✅ Verifica que `github` aparece como `connected`
6. ✅ Informa al usuario qué cambió y el estado final

### Variables que el agente necesita del usuario:
- `GITHUB_PERSONAL_ACCESS_TOKEN` — **Único secreto requerido**

> **Nota**: El prompt es **idempotente** (se puede ejecutar múltiples veces sin romper nada) y **seguro** (nunca hardcodea tokens).

---

## 🛠️ Configuración Manual (Paso a Paso)

### Prerrequisitos
- OpenCode v2.4.3+ instalado globalmente
- GitHub Personal Access Token (PAT) con scopes: `repo`, `read:org`, `workflow`, `gist`
  - Crear en: https://github.com/settings/tokens/new

### 1. Crear archivo de entorno seguro
```bash
mkdir -p ~/.config/opencode
# Opción interactiva (recomendada - token no queda en history):
read -rsp "GitHub PAT: " TOKEN && echo
echo "GITHUB_PERSONAL_ACCESS_TOKEN=$TOKEN" > ~/.config/opencode/.env
chmod 600 ~/.config/opencode/.env
```

### 2. Configurar opencode.jsonc
```bash
# Si no existe, créalo:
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

# Si YA existe, edita solo el bloque mcp.servers.github (preserva el resto)
# Puedes usar: nano ~/.config/opencode/opencode.jsonc
```

### 3. Proteger .env en .gitignore
```bash
grep -qxF '.env' ~/.config/opencode/.gitignore || echo '.env' >> ~/.config/opencode/.gitignore
grep -qxF '.env.*' ~/.config/opencode/.gitignore || echo '.env.*' >> ~/.config/opencode/.gitignore
```

### 4. Reiniciar y verificar
```bash
opencode service restart
sleep 2
opencode mcp list
# Debe mostrar: ✓ github  connected
```

---

## 🔧 Detalles Técnicos

### Configuración MCP (opencode.jsonc)
```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "mcp": {
    "servers": {
      "github": {
        "type": "remote",                           // Servidor remoto (no local)
        "url": "https://api.githubcopilot.com/mcp/", // Servidor oficial GitHub
        "oauth": false,                             // Deshabilita OAuth, usa PAT
        "headers": {
          "Authorization": "Bearer {env:GITHUB_PERSONAL_ACCESS_TOKEN}"
        }
      }
    }
  }
}
```

### Por qué esta configuración:
| Campo | Valor | Razón |
|-------|-------|-------|
| `type` | `remote` | Usa servidor hospedado por GitHub (sin Docker, sin build) |
| `url` | `api.githubcopilot.com/mcp/` | Endpoint oficial, siempre actualizado |
| `oauth` | `false` | Fuerza uso de PAT via header (evita flujo OAuth interactivo) |
| `headers.Authorization` | `Bearer {env:...}` | Inyección segura de secretos via variable de entorno |

### Variables de entorno soportadas por OpenCode
| Sintaxis | Descripción |
|----------|-------------|
| `{env:VAR}` | Sustituye por valor de variable de entorno |
| `{file:path}` | Sustituye por contenido de archivo |

> OpenCode resuelve `{env:...}` al iniciar el servicio. Por eso **reiniciar el servicio** es obligatorio tras cambiar `.env`.

---

## 🧪 Verificación y Troubleshooting

### Verificación exitosa
```bash
$ opencode mcp list
✓ github  connected
```

### Errores comunes y soluciones

| Error | Causa | Solución |
|-------|-------|----------|
| `npm error 404 @github/github-mcp-server` | Usaste config local con paquete inexistente | Usa `type: "remote"` con URL oficial (ver config arriba) |
| `Authorization header is badly formatted` | Variable no resuelta / servicio no reiniciado | `opencode service restart && opencode mcp list` |
| `401 Unauthorized` | Token inválido/expirado | Genera nuevo PAT en GitHub Settings → Tokens |
| `github failed: Connection refused` | Servicio OpenCode no corriendo | `opencode service restart` |
| Sin herramientas github_* | Config no cargada / permisos | Verifica `opencode.jsonc` y reinicia servicio |

### Debug avanzado
```bash
# Ver logs del servicio
tail -f ~/.local/share/opencode/log/opencode.log | grep -i mcp

# Test manual del token
curl -H "Authorization: Bearer $GITHUB_PERSONAL_ACCESS_TOKEN" https://api.github.com/user

# Ver config resuelta por OpenCode
opencode api get /api/config | jq '.mcp.servers.github'
```

---

## 🔐 Seguridad

### ✅ Buenas prácticas implementadas
- **Nunca** tokens en `opencode.jsonc` (usa `{env:VAR}`)
- `.env` con permisos `600` (solo owner read/write)
- `.env` en `.gitignore` (nunca se commitea)
- `.env.example` vacío como plantilla segura
- Script `setup.sh` no loggea el token

### ⚠️ Responsabilidades del usuario
- Generar PAT con **scopes mínimos necesarios**
- Rotar tokens periódicamente
- No compartir `.env` ni tokens
- Revocar tokens comprometidos inmediatamente

---

## 📋 Requisitos del Sistema

| Componente | Versión mínima | Notas |
|------------|----------------|-------|
| OpenCode | 2.4.3 | `opencode --version` |
| GitHub PAT | - | Scopes: `repo`, `read:org`, `workflow`, `gist` |
| jq | 1.6+ | Opcional (para merge seguro en script) |
| bash | 4.0+ | Para `setup.sh` |

---

## 🤝 Contribuir

1. Fork del repo
2. Crea branch: `git checkout -b feature/mejora`
3. Commit: `git commit -m "feat: descripción"`
4. Push: `git push origin feature/mejora`
5. Abre Pull Request

### Ideas de mejora bienvenidas:
- Soporte para GitHub Enterprise Server
- Configuración multi-cuenta (work/personal)
- Integración con 1Password/Bitwarden para tokens
- Tests automatizados
- Soporte Windows (PowerShell)

---

## 📄 Licencia

**MIT License** — Libre para uso personal, comercial y educativo.

> Este repositorio proporciona **plantillas y automatización**. Los secretos (PATs) son responsabilidad exclusiva de cada usuario y **nunca** forman parte del contenido versionado.

---

## 🔗 Enlaces Útiles

- [OpenCode Docs - MCP Servers](https://opencode.ai/docs/mcp-servers)
- [GitHub MCP Server Oficial](https://github.com/github/github-mcp-server)
- [Crear GitHub PAT](https://github.com/settings/tokens/new)
- [OpenCode Config Schema](https://opencode.ai/config.json)

---

*Generado para OpenCode v2.4.3+ • Compatible con Fedora, Ubuntu, Debian, Arch, macOS • Última actualización: Diciembre 2026*