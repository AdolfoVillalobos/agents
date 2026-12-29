# Configuración personal de Claude Code

Reglas, hooks y agentes que se cargan en Claude Code. `make install` los conecta con `~/.claude`. Las skills viven en `modules/personal`.

| Ruta | Contenido | Cómo se activa |
| --- | --- | --- |
| `rules/global/` | Reglas para todas las sesiones | Enlace `~/.claude/rules` |
| `rules/projects/` | Reglas de un solo repo | `@import` en el `CLAUDE.local.md` de ese repo |
| `agents/` | Subagentes | Enlace `~/.claude/agents` |
| `hooks/` y `hooks.json` | Scripts y el evento en que corre cada uno | Entradas en `~/.claude/settings.json` |

Editar una regla o un script existente aplica sin reinstalar. Al agregar o quitar un hook en `hooks.json`, repite `make install`.

El instalador solo administra los hooks de `hooks.json`. El resto de `settings.json` queda fuera del repo, porque otras herramientas también lo modifican.

Las reglas por proyecto se importan con la ruta del checkout principal:

```text
@~/.agents/claude/rules/projects/fintoc-rails-ruby.md
```

Este repositorio está pensado para ser público. Puede incluir convenciones de trabajo de Fintoc, pero no credenciales, datos de clientes, nombres de compañeros ni copias de código o documentos privados.
