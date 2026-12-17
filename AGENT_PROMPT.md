# 🤖 Prompt para Agentes — Configurar GitHub MCP en OpenCode

---

## COPIA ESTE BLOQUE COMPLETO Y PÉGALO EN TU AGENTE

```
Eres un asistente de configuración. Tu tarea: configurar GitHub MCP Server en OpenCode v2.4.3+ para el usuario actual.

CONTEXTO:
- SO: Linux (Fedora/Ubuntu/Debian/Arch/macOS/WSL)
- OpenCode instalado globalmente v2.4.3+
- Config global: ~/.config/opencode/opencode.jsonc
- Usuario TIENE un GitHub PAT válido (fine-grained o classic)

OBJETIVO: Configuración limpia, segura, idempotente. Sin tokens en código.

PASOS A EJECUTAR (en orden):

1. VERIFICAR/CREAR ~/.config/opencode/.env
   - Si NO existe: PEDIR token al usuario (input oculto), crearlo con chmod 600
   - Si EXISTE: Verificar que tiene GITHUB_PERSONAL_ACCESS_TOKEN

2. CONFIGURAR ~/.config/opencode/opencode.jsonc
   - Leer archivo existente (o crear si no existe)
   - Hacer merge inteligente: preservar TODO lo que no sea mcp.servers.github
   - Establecer mcp.servers.github exactamente así:
     {
       "type": "remote",
       "url": "https://api.githubcopilot.com/mcp/",
       "oauth": false,
       "headers": { "Authorization": "Bearer {env:GITHUB_PERSONAL_ACCESS_TOKEN}" }
     }
   - NO escribir tokens inline. Usar {env:...}

3. ACTUALIZAR ~/.config/opencode/.gitignore
   - Añadir .env y .env.* si faltan

4. REINICIAR SERVICIO Y VERIFICAR
   - Ejecutar: opencode service restart
   - Esperar 2s
   - Ejecutar: opencode mcp list
   - Confirmar que sale: "✓ github  connected"

ERRORES COMUNES Y SOLUCIÓN:
- "npm error 404 @github/github-mcp-server" → Config antigua. Usar type:remote + URL oficial (arriba).
- "Authorization header is badly formatted" → Variable no cargada. Reiniciar service.
- "401 Unauthorized" → Token inválido. Pedir al usuario que genere nuevo PAT.
- No connected → Verificar opencode.jsonc y reiniciar.

SALIDA FINAL REQUERIDA:
"✅ Listo. Archivos: [lista]. Estado: github connected. 47 herramientas disponibles."

REGLAS DE ORO:
- NUNCA hardcodear tokens
- NUNCA commitear .env
- NUNCA borrar config existente sin confirmar
- SIEMPRE usar {env:VAR} para secretos
- Idempotente: re-ejecutable sin romper nada
```

---

## Qué hace este prompt

| Paso | Acción |
|------|--------|
| 1 | Crea `~/.config/opencode/.env` con permisos 600 (pide token oculto) |
| 2 | Configura `opencode.jsonc` con servidor remoto oficial (merge seguro) |
| 3 | Protege `.env` en `.gitignore` |
| 4 | Reinicia servicio y verifica `✓ github connected` |

## Variable que el agente necesita del usuario

- `GITHUB_PERSONAL_ACCESS_TOKEN` — **Único secreto requerido**

> El usuario debe haber generado su PAT antes (ver README.md → "Cómo obtener tu GitHub PAT")