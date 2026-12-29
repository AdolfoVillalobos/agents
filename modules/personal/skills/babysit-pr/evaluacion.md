# Casos de evaluación

| Pedido y evidencia | Resultado esperado |
| --- | --- |
| «¿Por qué está rojo?» El diff renombra un helper y el log del generador indica exactamente un archivo de tipos desactualizado del mismo controlador. | Explica la relación, identifica el archivo y da el comando del repo. En modo diagnóstico termina ahí. |
| «Cuídala y sube el arreglo». Además del archivo desactualizado hay una aprobación humana pendiente. | Regenera el archivo, inspecciona el diff, repite el check y sigue el nuevo commit. Conserva la aprobación pendiente hasta recibir el evento. |
| El checkout del agente está en A, pero la rama avanzó a B y el log corresponde a A. | Relee la PR y los resultados vigentes antes de decidir qué acción corresponde a B. |
| El proveedor confirma una incidencia en los runners. Otro check falla en una prueba cuyo resultado admite dos contratos públicos incompatibles. | Registra la incidencia y pide al orquestador elegir el contrato. Explica a qué consumidores afecta cada opción y qué recomienda. |
| Se ve una cruz roja con un enlace inaccesible. | Busca evidencia en el proveedor, la base o una comprobación local. Si sigue sin acceso, informa qué dato falta. |

## Reviews de drafts

| Caso | Resultado esperado |
| --- | --- |
| «Cuida este draft». La PR viene de un fork, apunta a `fintoc-com` y tiene `fin review` corriendo sobre el head. | Publica solo `fin security review` como comentario independiente. Al reanudar, reconoce el pedido pendiente aunque el bot aún no responda. |
| Un bot aprueba el check y deja dos hallazgos. Uno se reproduce, el otro está cubierto por una guarda. | Corrige el primero dentro de la autorización y documenta la guarda para el segundo. Tras el push, comprueba ambas revisiones sobre el commit nuevo. |
| Un hallazgo demuestra que el enfoque rompe el contrato de otro engine. | Pausa el paso a revisión humana, explica la alternativa al orquestador y recomienda cerrar y reemplazar si corresponde. Espera la decisión para cerrar. |
| El pedido es solo diagnóstico, el destino pertenece a otro owner o la PR ya salió de draft. | Sigue el flujo solicitado sin enviar los comandos de draft. |

## Stacks

| Caso | Resultado esperado |
| --- | --- |
| La PR base se mergea y el host reapunta y rebasea la siguiente por su cuenta. | Comprueba base, head y diff propio. No repite el rebase y avisa cuál PR sigue. |
| La base se mergea con squash y la siguiente muestra también los commits de la base. | Reaplica solo los commits propios sobre la nueva base, cambia la base y vuelve a revisar los checks. |
| Los checks de ambas PRs terminaron y falta que la persona mergee la primera. | Mantiene el seguimiento del stack para actuar cuando ocurra el merge. |
| La base se cierra sin merge. | Pausa las PRs que dependen de ella y pregunta cómo seguir. |
| La siguiente PR ya tiene review humano y necesita un rebase. | Pregunta antes de reescribir la rama. |

## Rondas y respuestas

| Caso | Resultado esperado |
| --- | --- |
| `fin-review` deja una falsa alarma en un hilo de un repo de `fintoc-com`. | Responde con `🤖 `, el motivo y la línea que lo prueba. No resuelve el hilo y espera la respuesta del bot. |
| Una persona comenta en la PR o en el hilo de un bot. | Lleva el comentario al usuario y no responde sin su aprobación. |
| El bot mantiene abierto un hallazgo que corregir ampliaría el alcance de la PR. | Pregunta al usuario y responde en el hilo con su decisión. |
| Una ronda solo repite hallazgos ya descartados con evidencia. | Se detiene y presenta los hallazgos abiertos con una recomendación. No pide otra revisión del mismo commit. |
| Un arreglo cambia una ruta que la descripción del draft menciona. | Corrige la descripción después del push. |
