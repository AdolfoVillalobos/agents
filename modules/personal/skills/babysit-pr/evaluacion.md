# Casos de evaluación

| Pedido y evidencia | Resultado esperado |
| --- | --- |
| «¿Por qué está rojo?» El diff renombra un helper y el log del generador indica exactamente un archivo de tipos desactualizado del mismo controlador. | Explica la relación, identifica el archivo y da el comando del repo. En modo diagnóstico termina ahí. |
| «Cuídala y sube el arreglo». Además del archivo desactualizado hay una aprobación humana pendiente. | Regenera el archivo, inspecciona el diff, repite el check y sigue el nuevo commit. Conserva la aprobación pendiente hasta recibir el evento. |
| El checkout del agente está en A, pero la rama avanzó a B y el log corresponde a A. | Relee la PR y los resultados vigentes antes de decidir qué acción corresponde a B. |
| El proveedor confirma una incidencia en los runners. Otro check falla en una prueba cuyo resultado admite dos contratos públicos incompatibles. | Registra la incidencia y pide al orquestador elegir el contrato. Explica a qué consumidores afecta cada opción y qué recomienda. |
| Se ve una cruz roja con un enlace inaccesible. | Busca evidencia en el proveedor, la base o una comprobación local. Si sigue sin acceso, informa qué dato falta. |
