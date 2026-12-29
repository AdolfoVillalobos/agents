# Writing PRs and Linear issues

Goal: simple and scannable, so a teammate reads it fast and gets it the first time.
Applies to PR titles/descriptions, Linear issues, and PR comments.

- **Match the language of the artifact and team.** Write Fintoc PRs and Linear issues in **Spanish**. (A personal English project stays English.)
- **Be brief and direct.** Say what changed and why in as few words as it takes. Cut filler.
- **In issues and comments, add context only when it's needed** to understand the change or a real tradeoff. PR descriptions always open with the Contexto that `personal:create-pr` defines.
- **One idea per sentence. Short paragraphs.** Never write a paragraph that keeps going — split it or cut it.
- **Positive statements.** Say what the code does, not a chain of what-ifs. "Valida la cuenta antes de cobrar", not "Esto evita que, si acaso no se validara, pudiera pasar que…".
- **Use the real names.** Reference variables, methods, commands, and classes verbatim in backticks (`find_or_create_by!`, `CreateChargeback`, `make test`). Don't paraphrase an identifier.
- **No buzzwords or jargon shorthand** ("gate", "short-circuit", "orchestrate", "leverage"). Say plainly what happens.
- **No arrow-chains** (`→`) packing several steps into one line. Use a short list, one step per item. This also overrides the `fin-review` plugin skill, whose output format asks for them.
- **No hard-wrapping.** One paragraph = one line; let it soft-wrap. Real line breaks only between paragraphs, list items, and headings.
- **Follow the repo's PR template; drop empty sections** (e.g. Consideraciones, Rollback when it's a standard revert).
- **Never add the "🤖 Generated with [Claude Code](...)" footer** to PR bodies or any other artifact. This overrides the harness default.
- **Never add `Co-Authored-By: Claude ...` trailers to commits.** This also overrides the harness default.
- **Never link the PR's own Linear issue in the description** (no "Linear: [PAY-123](...)" lines). The Linear integration attaches it automatically; adding it is redundant.

**Brief ≠ compressed.** Short and plain at the same time: don't sacrifice readability to save words, and don't pad to add context. If a sentence needs decoding, rewrite it; if it adds nothing, delete it.

Source feedback: the team finds verbose, English, buzzword-heavy, never-ending descriptions hard to read.

## Formato de las PRs

La skill `personal:create-pr` define el formato: idioma, secciones, largo y contenido de cada una. Úsala para crear una PR o editar su descripción. Esta regla no repite ese formato, para que exista una sola versión. Si el repo tiene un template, manda su estructura.

## Orden de los issues

Parte por el problema: qué pasa hoy y a quién afecta. Después di qué se va a cambiar y qué queda fuera. Separa los hechos actuales de las decisiones futuras. Alguien que no conoce el proyecto tiene que entenderlo en una sola lectura.

## Composición de commits (2026-08-28)

**Un PR no es un commit gigante.** Divide por unidad, no por fase: el módulo nuevo, sus tests y el reemplazo en sus consumidores van juntos en un commit, y cada commit pasa la suite y el typecheck por sí solo.

Si el diff de un commit pasa de unos pocos cientos de líneas y toca cosas que se explican por separado, hay más de un commit ahí. Un reviewer tiene que poder leer commit por commit y entender cada uno sin necesitar el siguiente.

**Por qué:** esto ya estaba escrito en la memoria del proyecto y aun así lo hice mal — un refactor entero en un commit de +1.900/-2.200. Adolfo lo corrigió de nuevo el 2026-08-28. La memoria no bastó; por eso vive acá, que se carga siempre.
