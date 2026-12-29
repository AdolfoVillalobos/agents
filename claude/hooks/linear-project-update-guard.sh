#!/usr/bin/env bash
# PreToolUse hook. Bloquea que cualquier agente publique, edite o borre un
# project update de Linear.
#
# Un project update lo lee todo el equipo en el feed del proyecto y en Slack.
# Ya pasó dos veces que un agente publicó uno sin autorización de Adolfo, y no
# hay forma de despublicarlo sin que alguien lo haya visto. Leer proyectos,
# issues y updates existentes sigue permitido: lo único que se corta es la
# escritura.
#
# Cubre dos caminos:
#   1. Las tools del MCP de Linear, sin importar el nombre del servidor:
#      save_status_update / delete_status_update y
#      CreateProjectUpdate / UpdateProjectUpdate / DeleteProjectUpdate.
#   2. Llamadas directas al GraphQL de Linear desde Bash (projectUpdateCreate,
#      projectUpdateUpdate, projectUpdateDelete).

payload="$(cat)"

read_field() {
  printf '%s' "$payload" | python3 -c "
import json,sys
data = json.load(sys.stdin)
if sys.argv[1] == 'tool_name':
    print(data.get('tool_name',''))
else:
    print(json.dumps(data.get('tool_input',{})))
" "$1" 2>/dev/null || true
}

deny() {
  python3 -c '
import json,sys
print(json.dumps({"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":sys.argv[1]}}))' "$1"
  exit 0
}

reason="Los project updates de Linear los publica Adolfo, nunca un agente: los lee todo el equipo y ya se publicaron dos sin su autorización. Escribí el texto del update en el chat para que él lo copie y lo publique desde Linear. Leer el proyecto y sus updates existentes sigue permitido."

tool_name="$(read_field tool_name)"

case "$tool_name" in
  mcp__*[Ll]inear*__save_status_update|mcp__*[Ll]inear*__delete_status_update|\
  mcp__*[Ll]inear*__CreateProjectUpdate|mcp__*[Ll]inear*__UpdateProjectUpdate|mcp__*[Ll]inear*__DeleteProjectUpdate)
    deny "$reason"
    ;;
  Bash)
    command="$(printf '%s' "$payload" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("tool_input",{}).get("command",""))' 2>/dev/null || true)"
    if printf '%s' "$command" | grep -qiE 'projectUpdate(Create|Update|Delete)'; then
      deny "$reason"
    fi
    ;;
esac

exit 0
