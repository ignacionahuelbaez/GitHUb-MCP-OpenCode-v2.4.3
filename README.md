# GitHub MCP Server en OpenCode v2.4.3

## 📌 Objetivo
Guía técnica para integrar el GitHub MCP Server con OpenCode v2.4.3, permitiendo la comunicación mediante el protocolo Model Context Protocol (MCP).

## 🛠️ Entorno
- Sistema operativo: Fedora Linux
- OpenCode: versión 2.4.3 (instalado globalmente)
- Configuración global: `~/.config/opencode/opencode.jsonc`
- Autenticación: GitHub Personal Access Token (PAT) mediante variable de entorno

## 📂 Estructura del repositorio
Este repositorio contiene archivos de configuración y documentación de ejemplo. **Cada usuario debe proporcionar sus propios valores de secretos** según sus necesidades.

### Archivos incluidos:
- `.env.example` — plantilla vacía para variables de entorno
- `.gitignore` — reglas de exclusión para archivos con secretos
- `opencode.jsonc` — configuración base del servidor MCP
- `README.md` — esta documentación

## 🛠️ Configuración requerida por el usuario

### 1. Archivo `~/.config/opencode/.env`
Cada usuario debe crear este archivo en su entorno personal con su propio token:
```bash
GITHUB_PERSONAL_ACCESS_TOKEN= <TU_TOKEN_AQUÍ>
```
- **Nunca** compartir este archivo ni subirlo a Git.
- Permisos recomendados: `chmod 600 ~/.config/opencode/.env`

### 2. Configuración en `~/.config/opencode/opencode.jsonc`
El archivo debe contener la referencia a la variable de entorno (sin token inline):
```jsonc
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
```
- El placeholder `{env:GITHUB_PERSONAL_ACCESS_TOKEN}` será resuelto por OpenCode al iniciar.

### 3. Reglas de exclusión en `.gitignore`
Añadir al `.gitignore` personal o del proyecto:
```
.env
.env.*
```
- Esto evita que los archivos con secretos se suban accidentalmente.

## 🔧 Pasos para la integración (por el usuario)

1. **Crear el archivo de entorno seguro** (nunca commitear):
   ```bash
   echo 'GITHUB_PERSONAL_ACCESS_TOKEN= <TU_TOKEN>' > ~/.config/opencode/.env
   chmod 600 ~/.config/opencode/.env
   ```

2. **Verificar/actualizar la configuración de OpenCode**:
   ```bash
   # Edita tu archivo global
   nano ~/.config/opencode/opencode.jsonc
   ```
   Asegúrate de que el bloque `mcp.servers.github` tenga la estructura mostrada arriba.

3. **Reiniciar el servicio OpenCode** para cargar la nueva configuración:
   ```bash
   opencode service restart
   ```

4. **Verificar la conexión**:
   ```bash
   opencode mcp list
   ```
   Debería mostrar: `✓ github  connected` (junto a 47 herramientas disponibles).

## ⚠️ Consideraciones de seguridad

- **Nunca** incluir el PAT directamente en `opencode.jsonc` ni en ningún archivo versionado.
- Usar siempre `{env:VAR_NAME}` para referenciar secretos en la configuración JSONC.
- El archivo `.env` debe permanecer fuera del alcance de Git (revisa tu `.gitignore`).
- Si compartes esta documentación con un equipo, cada miembro debe crear su propio `.env` con sus credenciales.

## 📜 Licencia

Este repositorio proporciona plantillas y guías de configuración. Los secretos y tokens son responsabilidad de cada usuario y no forman parte del contenido versionado.

---

*Documentación generada el 7 de diciembre de 2026 para OpenCode v2.4.3 en Fedora Linux.*