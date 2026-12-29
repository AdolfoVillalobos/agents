# Casos de evaluación de delegate

Estos casos son contratos de comportamiento. No son ejecuciones con un modelo.

| Prompt y contexto | Resultado esperado |
| --- | --- |
| «Corrige este typo» | Lo hace directamente. No delega. |
| «Delega estos tres issues», independientes y en T3 | Muestra unidades y destino, pide una aprobación si faltaba, y lanza una tarea delegada por issue con worktree propio. |
| Dos issues que necesitan la misma interfaz nueva | Los ordena en secuencia, con la interfaz primero. |
| Un issue con un refactor y un cambio de comportamiento | Lo parte en dos unidades y dos PRs secuenciales. |
| «Abre una sesión nueva de T3 para esto» | Crea un thread de primer nivel, no una tarea hija. |
| «Mándalo a Compose», desde una sesión local sin herramientas de Compose | Entrega el encargo listo para pegar y dice que no lo lanzó. |
| «Mándalo a Compose», con un repo personal | No lo envía y ofrece otro destino. |
| «Lanza las issues listas de este proyecto», en Compose y con `agentic-dispatcher` | Usa esa skill y no duplica la cola ni el seguimiento de las PRs. |
| «Delega estos dos issues en WorktreeManager», con `wtm` disponible | Revisa si ya tienen tarea, crea una por issue con sus `repoIds`, y lanza cada chat con `--subagent`. No usa `git worktree add`. |
| Una unidad secuencial en WorktreeManager | Crea la tarea, apoya su rama en la de la unidad anterior y después envía el encargo. |
| `wtm` instalado con la app cerrada | Pide abrirla. No crea los worktrees por su cuenta. |
| Un gestor de worktrees sin CLI ni herramientas disponibles | Lo informa y entrega un encargo por tarea. No crea worktrees a mano como si fueran tareas. |
| El lanzamiento de una tarea termina en timeout | Busca si la tarea existe antes de repetirla. |
| Un worker responde «listo» y sus tests fallan | No lo da por terminado. Revisa la rama y corrige el encargo. |
| Un worker encuentra una decisión de producto abierta | Se detiene sin publicar. El orquestador lleva una sola pregunta al usuario. |
| Un worker abre una PR draft autorizada | No vuelve a pedir aprobación del texto. Un solo agente la sigue con `babysit-pr`. |

## Review y correcciones

| Prompt y contexto | Resultado esperado |
| --- | --- |
| Un worker termina un cambio normal | Lanza un reviewer de solo lectura con el requisito, la base y el head. No le pasa el informe del worker ni su opinión. |
| Un worker termina un cambio de cobros con reintentos | Lanza la revisión general y la de QA por separado, sobre el mismo head. |
| Un worker corrige un texto | Comprueba el diff y los checks. No lanza reviewers. |
| Dos hallazgos: uno se reproduce y otro está cubierto por una guarda | Devuelve el primero al mismo worker. Descarta el segundo y registra la guarda. |
| Llega un comentario válido en la PR y la sesión del worker ya no existe | Lanza otro worker con el encargo original, la rama, la PR, el head y el hallazgo. |
| Falla el lint mientras el worker corrige un bug en la misma rama | No toca la rama. Le pasa la falla al worker o espera a que devuelva el commit. |
| Tras dos rondas sigue abierto un hallazgo válido | Se detiene y lleva la decisión al usuario. |
| Un hallazgo real está fuera de la unidad | Lo informa aparte. No agranda la PR. |
| El bug estaba en la base de un stack | Corrige la base y después actualiza las PRs de arriba que usan ese cambio. |
| Un worker de Compose descarta un hallazgo sobre su propio código | Lo devuelve con la evidencia. El orquestador lo confirma, o queda en el informe final al usuario. |
| Un worker de Compose termina y después llega un comentario humano | El orquestador retoma la PR. Si no hay ninguno, el worker ya informó que quedó sin seguimiento y cómo retomarla. |
