# Evaluar la guía de lectura

| Pedido | Resultado esperado |
| --- | --- |
| «¿Por dónde empiezo a leer este diff?» sobre una PR apilada | Señala una entrada y una decisión del cambio respecto de la rama padre. |
| «Prepáralo para lectura humana» sobre un fix de una línea sin publicar | Una frase ubica el cambio y su efecto. La rama y los cambios locales conservan su estado. |
| «Prepara la guía y abre el draft» | Entrega la guía por separado y sigue el flujo de `create-pr` para el draft. |
| «Revisa esta PR buscando regresiones» | Corresponde a `code-review`. El entregable son hallazgos sustentados. |

## Aplicación a una PR real

Pedido aplicado a la [PR #11](https://github.com/AdolfoVillalobos/agents/pull/11) a partir del diff entre sus ramas antes del merge (`20263ef^1...20263ef^2`).

> Empieza en `scripts/install_modules.py`, función `install`. Antes, ambos clientes descubrían las skills mediante enlaces a una carpeta compartida. Ahora cada cliente registra el marketplace e instala sus módulos. Revisa en qué momento se retiran los enlaces antiguos: si falla el registro de un módulo, quien ya usaba la colección debe conservar su acceso. El caso `test_native_failure_preserves_legacy_aliases` en `tests/test_install.py` muestra esa condición.

Guía producida en Codex leyendo la skill de este checkout y el diff histórico. La selección automática en una sesión nueva y la lectura en Claude Code quedan por evaluar.
