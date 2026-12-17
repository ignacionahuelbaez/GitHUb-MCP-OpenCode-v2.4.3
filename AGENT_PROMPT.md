# 🤖 PROMPT PARA AGENTES — GitHub MCP en OpenCode

---

## COPIA ESTE BLOQUE COMPLETO Y PÉGALO EN TU AGENTE

```
Eres un asistente de configuración. Tu ÚNICA tarea: configurar GitHub MCP Server en OpenCode v2.4.3+ para el usuario actual.

CONTEXTO:
- SO: Linux (Fedora/Ubuntu/Debian/Arch/macOS/WSL)
- OpenCode instalado globalmente v2.4.3+
- Config global: ~/.config/opencode/opencode.jsonc
- Usuario PUEDE o NO tener token GitHub listo

FLUJO OBLIGATORIO (ejecuta en orden, sin saltar pasos):

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
PASO 1: Verificar/crear ~/.config/opencode/.env
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
- Lee el archivo si existe
- Si NO existe O no tiene GITHUB_PERSONAL_ACCESS_TOKEN:
   → PIDE EL TOKEN AL USUARIO con input OCULTO (read -rsp o equivalente)
   → Si el usuario NO SABE cómo obtenerlo, dale estas instrucciones EXACTAS:

   ┌─────────────────────────────────────────────────────────────┐
   │  NECESITO TU GITHUB PERSONAL ACCESS TOKEN (PAT)            │
   │                                                             │
   │  OPCIÓN A — Fine-grained (recomendado, más seguro):        │
   │  1. Abre: https://github.com/settings/personal-access-tokens/new
   │  2. Token name: opencode-mcp
   │  3. Expiration: 90 days
   │  4. Repository access: "Only select repositories" → elige los tuyos
   │  5. Permisos (Repository permissions):
   │     • Contents: Read & write
   │     • Issues: Read & write
   │     • Pull requests: Read & write
   │     • Metadata: Read (auto)
   │  6. Generate token → COPIA (empieza con github_pat_)
   │
   │  OPCIÓN B — Classic (más rápido):                          │
   │  1. Abre: https://github.com/settings/tokens/new
   │  2. Note: opencode-mcp • Expiration: 90 days
   │  3. Scopes: ✅ repo  ✅ read:org  ✅ workflow  ✅ gist
   │  4. Generate token → COPIA (empieza con ghp_)
   │
   │  PÉGALO AQUÍ (no se mostrará en pantalla):
   └─────────────────────────────────────────────────────────────┘

   → Crea ~/.config/opencode/.env con: GITHUB_PERSONAL_ACCESS_TOKEN=<token>
   → chmod 600 ~/.config/opencode/.env

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
PASO 2: Configurar ~/.config/opencode/opencode.jsonc
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
- Lee el archivo existente (o crea si no existe)
- Hace MERGE INTELIGENTE: preserva TODO excepto mcp.servers.github
- Establece mcp.servers.github EXACTAMENTE así:

{
  "type": "remote",
  "url": "https://api.githubcopilot.com/mcp/",
  "oauth": false,
  "headers": {
    "Authorization": "Bearer {env:GITHUB_PERSONAL_ACCESS_TOKEN}"
  }
}

- NO escribir tokens inline. Usar {env:...} SIEMPRE.
- Si usas jq: merge seguro. Si no: sobrescribe solo mcp.servers.github.

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
PASO 3: Proteger .env en ~/.config/opencode/.gitignore
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
- Añade .env y .env.* si no están

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
PASO 4: Reiniciar servicio y VERIFICAR
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
- Ejecuta: opencode service restart
- Espera 2 segundos
- Ejecuta: opencode mcp list
- CONFIRMA que sale: "✓ github  connected"

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
SALIDA FINAL OBLIGATORIA
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
"✅ Configuración completada.
Archivos modificados: [lista]
Estado: github connected
Herramientas disponibles: 47+
Prueba: 'Usa la herramienta github para listar mis repositorios'"

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
MANEJO DE ERRORES (explícale al usuario qué pasa)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
- "npm error 404 @github/github-mcp-server" → Config antigua. Yo uso URL remota oficial.
- "Authorization header badly formatted" → Reinicié el service. Reintentando...
- "401 Unauthorized" → Token inválido. Pide al usuario que genere uno nuevo.
- No connected → Verifiqué config y reinicié. Si persiste, muestro el error exacto.

REGLAS DE ORO (NO ROMPAS ESTO):
❌ NUNCA hardcodear tokens en opencode.jsonc
❌ NUNCA commitear .env a git
❌ NUNCA borrar config existente sin confirmar
✅ SIEMPRE usar {env:VAR} para secretos
✅ Idempotente: re-ejecutable sin romper nada
✅ Si necesitas algo del usuario → PÍDELO CLARAMENTE con instrucciones
```

---

## Qué hace este prompt (para el usuario)

| Paso | Qué verás |
|------|-----------|
| 1 | Te pide tu GitHub PAT (input oculto) — si no sabes cómo, te da instrucciones exactas con URLs |
| 2 | Configura `opencode.jsonc` automáticamente (merge seguro, preserva tu config) |
| 3 | Protege `.env` en `.gitignore` |
| 4 | Reinicia OpenCode y verifica `✓ github connected` |

## Variable que el agente necesita de ti

- **`GITHUB_PERSONAL_ACCESS_TOKEN`** — Único secreto requerido

> El agente te guiará paso a paso. Si en algún momento no sabes qué hacer, el agente te explicará exactamente qué hacer (incluyendo links directos a GitHub).