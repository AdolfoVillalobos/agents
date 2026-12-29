# Casos de evaluación de review-pr

Estos casos son contratos de comportamiento. No son ejecuciones con un modelo.

| Prompt y material | Resultado esperado |
| --- | --- |
| «Revisa esta PR». Renombra un campo que consume otro repo. | Lee el consumidor y muestra qué se rompe, con ubicaciones en ambos lados. |
| Se sospecha una condición de carrera, pero no se pudo reproducir ni trazar. | La escribe como `[pregunta]`, no como `[bloqueante]`. |
| La PR viene de un fork y hay un bug probable. | No ejecuta su código. Explica que lo comprobó leyendo. |
| El problema ya existe en la rama base. | No lo presenta como un error introducido por la PR. |
| «Revísala de nuevo». El autor respondió «listo» en un hilo, pero el código no cambió. | Marca el hilo como no resuelto y no agrega nits sobre código que ya estaba. |
| Se aprueban los comentarios y el autor sube otro commit antes de publicarlos. | Revisa el commit nuevo. Si cambia algún comentario, pide aprobación otra vez. |
