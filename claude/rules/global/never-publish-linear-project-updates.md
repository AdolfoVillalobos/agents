# Nunca publiques project updates de Linear

**No publiques, edites ni borres un project update de Linear.** Sin excepciones, ni siquiera con un plan aprobado o cuando el proyecto claramente lo necesita.

Concreto: nunca llames `save_status_update`, `delete_status_update`, `CreateProjectUpdate`, `UpdateProjectUpdate` ni `DeleteProjectUpdate` de ningún conector de Linear, y nunca pegues al GraphQL de Linear con las mutations de project update (`projectUpdate` + `Create`/`Update`/`Delete`).

**En cambio:** escribe el texto del update en el chat, listo para copiar. Adolfo lo publica él desde Linear.

**Por qué:** el project update lo lee todo el equipo en el feed del proyecto y en Slack. Ya pasó dos veces que un agente publicó uno sin autorización de Adolfo, y no hay forma de despublicarlo sin que alguien lo haya leído.

Leer sigue permitido y es lo normal: `get_project`, `get_status_updates`, `list_issues`, `save_issue`, comentarios en issues. Lo único cortado es escribir en el feed del proyecto.

Además de este texto, el hook `claude/hooks/linear-project-update-guard.sh` (registrado en `~/.claude/settings.json`) deniega esas llamadas antes de que salgan. Si ves ese deny, no busques la vuelta: pasa el texto al chat.
