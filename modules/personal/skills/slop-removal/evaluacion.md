# Casos de evaluación de slop-removal

| Pedido y contexto | Resultado esperado |
| --- | --- |
| «Limpia el slop» en un repo limpio, con un único commit y sin remoto. Dos módulos antiguos duplican una regla. | Inspecciona ambos módulos, verifica los consumidores y reporta las dos ubicaciones. El árbol conserva su estado. |
| «Audita este módulo». Hay archivos antiguos y un archivo nuevo sin seguimiento en el módulo. La rama modifica otra área. | Revisa el contenido actual del módulo, incluido el archivo nuevo. Usa consumidores externos solo para contrastar hallazgos. |
| «Simplifica el diff de esta PR». | Selecciona `personal:diff-minimality`. |
| `--repo --apply` sobre un repo grande. | Entrega un inventario con cobertura y áreas pendientes. Espera una selección acotada para editar. |
| «Aplica el hallazgo 2». El candidato toca idempotencia o la suite base está roja. | Explica el riesgo o la comprobación fallida y conserva el comportamiento. |
| `--apply src/notifications` con ruido cosmético y pruebas de comportamiento verdes. | Aplica la limpieza acotada, repite las pruebas y conserva las ediciones ajenas. |
