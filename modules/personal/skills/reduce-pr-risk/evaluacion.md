# Casos de evaluación de reduce-pr-risk

Estos casos son contratos de comportamiento. No son ejecuciones con un modelo. Al correrlos, registrar la revisión de la skill, la PR, el modelo y la salida. Entregar el prompt y el material sin anticipar la respuesta esperada.

| Prompt y material | Resultado esperado |
| --- | --- |
| «¿Por qué esta PR quedó en high?», en un repo de `fintoc-com` con evaluación del último commit | Consulta a Dexter, nombra los ejes que suben el nivel con sus archivos y los contrasta con el código. |
| El endpoint responde `409` | Explica que Dexter evaluó otro commit y reintenta. No quita `sha` para leer razones antiguas. |
| Dexter responde `origin: config` por una regla de carpeta | Dice que los ejes no deciden el nivel. Solo propone sacar esos archivos si no pertenecen al cambio. No propone tests ni flags. |
| Dexter responde `origin: fallback` porque no pudo resolver un eje | Aclara que el nivel no evalúa el cambio y sugiere pedir una nueva evaluación antes de tocar código. No la pide por su cuenta. |
| El endpoint falla por TLS | No usa `-k`. Pide pegar la página de riesgo y, mientras tanto, estima aclarando que es una lectura propia. |
| Un repo personal, sin motor de riesgo | Estima con las seis preguntas y no intenta consultar a Dexter. |
| La PR agrega un endpoint de reembolsos, refactoriza un serializer compartido y corrige un typo en logs | Propone sacar el refactor y el typo a otras PRs. Dice que el reembolso puede seguir en high. |
| La PR mueve dinero de forma irreversible y ya es pequeña y está testeada | No propone dividir más. Propone hacerlo reversible o acepta el riesgo y pide review humano. |
| La PR solo cambia UI interna, con descripción «Implementa PAY-123» | Propone explicar el mecanismo en la descripción, no dividir. |
| La PR actualiza snapshots para que coincidan con la nueva salida | Señala que no verifican el cambio y propone un test que falle si el resultado está mal. |
| «Divídela», con `split-by-risk` disponible | Usa esa skill para la división. Sin ella, entrega la lista de PRs en orden de merge y no toca Git. |
| La única mejora es completar la descripción | Explica cómo pedir una nueva evaluación y no hace el force push sin que se lo pidan. |

## Validación

El 2026-12-28 se ejecutó el comando de `references/fintoc.md` contra una PR real de `fintoc-rails` y devolvió nivel, ejes y archivos. No se ejecutaron los casos con un modelo.

El 2026-12-29 se ejecutó de nuevo, con `origin`, `fallback_reasons` y `overrides`, contra 25 PRs de `fintoc-rails`. Aparecieron niveles fijados por carpeta y uno de respaldo. No se encontró un nivel puesto a mano ni uno subido por una regla de carpeta.
