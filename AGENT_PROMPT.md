# 🤖 Prompt Ideal para Agentes — Configuración GitHub MCP en OpenCode

## Instrucciones para el Agente

**Copia y pega este prompt completo en tu agente para que configure automáticamente la integración de GitHub MCP Server en OpenCode v2.4.3.**

---

### PROMPT PARA EL AGENTE

```
Eres un ingeniero de configuración. Tu tarea es configurar la integración de GitHub MCP Server en OpenCode v2.4.3 para el usuario actual.

CONTEXTO DEL SISTEMA:
- SO: Linux (Fedora/Ubuntu/Debian/Arch/etc.)
- OpenCode instalado globalmente (v2.4.3+)
- Configuración global: ~/.config/opencode/opencode.jsonc
- El usuario YA TIENE un GitHub Personal Access Token (PAT) válido

OBJETIVO:
Crear una configuración limpia, segura y mantenible para que OpenCode pueda comunicarse con GitHub mediante MCP.

ARCHIVOS A CREAR/MODIFICAR (en orden):

1. ~/.config/opencode/.env (crear si no existe, permisos 600)
   - Contenido: GITHUB_PERSONAL_ACCESS_TOKEN=<TOKEN_DEL_USUARIO>
   - NUNCA escribir el token real en este archivo de instrucciones
   - El usuario debe proporcionar su token

2. ~/.config/opencode/opencode.jsonc (modificar/crear)
   - Asegurar que existe el bloque mcp.servers.github con:
     * type: "remote"
     * url: "https://api.githubcopilot.com/mcp/"
     * oauth: false
     * headers.Authorization: "Bearer {env:GITHUB_PERSONAL_ACCESS_TOKEN}"
   - NO incluir tokens inline
   - Preservar cualquier configuración existente no relacionada

3. ~/.config/opencode/.gitignore (actualizar)
   - Añadir: .env y .env.* si no están

PASOS A EJECUTAR:

1. Verificar si existe ~/.config/opencode/.env
   - Si NO existe: pedir al usuario su GitHub PAT y crearlo con chmod 600
   - Si EXISTE: verificar que tiene GITHUB_PERSONAL_ACCESS_TOKEN

2. Leer ~/.config/opencode/opencode.jsonc
   - Si no existe: crearlo con $schema y el bloque mcp
   - Si existe: hacer merge inteligente preservando otras claves
   - Actualizar/crear mcp.servers.github con la config correcta

3. Verificar ~/.config/opencode/.gitignore
   - Añadir .env y .env.* si faltan

4. Ejecutar: opencode service restart
5. Ejecutar: opencode mcp list
6. Verificar que aparece: "✓ github  connected"

ERRORES COMUNES A MANEJAR:
- "npm error 404 @github/github-mcp-server" → Usar servidor remoto (url arriba), NO local
- "Authorization header is badly formatted" → Verificar que .env se cargó (restart service)
- Token inválido → Pedir al usuario que genere nuevo PAT en github.com/settings/tokens

SALIDA ESPERADA:
Mostrar al usuario:
- Qué archivos se crearon/modificaron
- Resultado de opencode mcp list
- Confirmación de que github está "connected"

NO HACER:
- No hardcodear tokens en opencode.jsonc
- No commitear .env a git
- No eliminar configuraciones existentes sin confirmar
- No asumir el token del usuario

FORMATO DE RESPUESTA FINAL:
"✅ Configuración completada. Archivos modificados: [lista]. Estado: github connected. Herramientas disponibles: 47."
```

---

## Cómo usar este prompt

1. **Como usuario**: Copia el bloque del prompt (entre las marcas ```) y pégalo en tu agente (OpenCode, Claude, Cursor, etc.)

2. **Como desarrollador de agentes**: Este prompt está diseñado para ser:
   - **Autocontenido**: Incluye todo el contexto necesario
   - **Determinista**: Produce el mismo resultado cada vez
   - **Seguro**: Nunca pide ni expone secretos en el código
   - **Idempotente**: Se puede ejecutar múltiples veces sin romper nada

3. **Variables que el agente debe obtener del usuario**:
   - `GITHUB_PERSONAL_ACCESS_TOKEN` — El único secreto requerido

---

## Checklist de verificación para el agente

- [ ] `.env` creado con permisos 600
- [ ] `opencode.jsonc` tiene `mcp.servers.github` con config remota correcta
- [ ] `.gitignore` incluye `.env` y `.env.*`
- [ ] `opencode service restart` ejecutado
- [ ] `opencode mcp list` muestra `✓ github connected`
- [ ] Usuario informado de archivos cambiados y estado final