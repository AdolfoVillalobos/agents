#!/usr/bin/env bash
# PreToolUse hook (Bash, scoped a `gh pr *` via el campo `if` en settings.json).
#
# Tres cosas que se repiten y que un chequeo determinístico agarra mejor que yo:
#
#   1. `gh pr create` sin `--draft`. En los repos de Fintoc un PR ready
#      auto-asigna reviewers antes de que Adolfo lo mire. Se BLOQUEA.
#   2. Un cuerpo largo. La skill `create-pr` pone el límite en 180 palabras. Se
#      PREGUNTA.
#   3. `gh pr edit --body*` saca el PR de draft sin avisar. Se PREGUNTA, para
#      acordarse de verificar `isDraft` después.

payload="$(cat)"
command="$(printf '%s' "$payload" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("tool_input",{}).get("command",""))' 2>/dev/null || true)"

case "$command" in
  *"gh pr create"*) action="create" ;;
  *"gh pr edit"*)   action="edit" ;;
  *)                exit 0 ;;
esac

deny() {
  python3 -c '
import json,sys
print(json.dumps({"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":sys.argv[1]}}))' "$1"
  exit 0
}

ask() {
  python3 -c '
import json,sys
print(json.dumps({"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"ask","permissionDecisionReason":sys.argv[1]}}))' "$1"
  exit 0
}

if [ "$action" = "create" ] && ! printf '%s' "$command" | grep -q -- "--draft"; then
  deny "Este \`gh pr create\` no lleva \`--draft\`. Todo PR se abre como draft: un PR ready auto-asigna reviewers antes de que Adolfo lo revise. Agregá \`--draft\` y volvé a intentar."
fi

# El cuerpo, cuando viene de un archivo: contarlo es barato y es el único chequeo
# de largo que no depende de que yo me acuerde.
body_file="$(printf '%s' "$command" | sed -n 's/.*--body-file[= ]*\([^ ]*\).*/\1/p' | tr -d "\"'")"
if [ -n "$body_file" ] && [ -f "$body_file" ]; then
  # Sin contar los marcadores de Markdown (`##`, `-`, `[x]`).
  words="$(sed 's/\[[ x]\]//g' "$body_file" | tr -s '[:space:]' '\n' | grep -c '[[:alnum:]]')"
  if [ "$words" -gt 180 ]; then
    ask "El cuerpo del PR tiene $words palabras y el límite de la skill \`create-pr\` es 180. Releelo y cortá lo que el diff ya muestra, o aprobá si el cambio de verdad lo justifica."
  fi
fi

if [ "$action" = "edit" ] && printf '%s' "$command" | grep -q -- "--body"; then
  ask "\`gh pr edit --body\` saca el PR de draft. Después de esto verificá con \`gh pr view <n> --json isDraft\` y, si quedó ready, devolvelo con \`gh pr ready <n> --undo\`."
fi

exit 0
