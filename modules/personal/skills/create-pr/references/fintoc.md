# Referencia de Fintoc

Esta reescritura parte de la versión de `create-pr` aportada por el usuario el 2026-09-14. Los ejemplos conservan su registro de escritura e incorporan los ajustes posteriores acordados.

## Convenciones

- Ejemplo de título: `[ONB-453] Agregar modelo y migración de OrganizationSetupLink`.
- En GitHub se puede usar `gh` para crear el draft y asignarlo al usuario autenticado.

## Linear y ramas

El tracker de Fintoc es Linear. Recuperar el nombre de rama sugerido mediante la integración disponible o la acción Copy git branch name del issue. Se usa el valor devuelto tal cual, aunque esté en inglés. Una rama `onb-453-feature` corresponde a `ONB-453`.

Ejemplo ilustrativo: si Linear devuelve `adolfo/onb-453-multi-documento` y esa rama pertenece a otro PR, una variante para un alcance distinto sería `adolfo/onb-453-multi-documento-serializer`. Ambos PRs conservan `[ONB-453]` en el título. La variante es una convención de esta skill, no un nombre generado por Linear.

Linear admite asociar PRs mediante el ID en la rama o el título y varios PRs a un mismo issue. Esto permite mantener la descripción sin URLs de Linear. La asociación depende de la integración configurada y debe verificarse. Fuente: [documentación de GitHub en Linear](https://linear.app/docs/github#linking-linear-issues-to-github-prs), consultada el 2026-09-21.

## Ejemplo de narrativa de commits

Para habilitar varios documentos por slot:

1. **Permitir varios documentos en slots configurados como multi.** Incluye el flag, las restricciones y los tests del nuevo comportamiento.
2. **Exponer documents[] conservando document para clientes existentes.** Incluye la serialización y los tests de compatibilidad.
3. **Habilitar la carga múltiple en el formulario.** Incluye la interfaz y los tests del flujo.

La secuencia cuenta una historia: qué permite el modelo, cómo se expone y cómo se usa. Un solo commit con las tres partes obligaría a reconstruir ese orden desde el diff. Los títulos son ilustrativos; el idioma sigue las convenciones del repositorio. Cada paso contiene lo necesario para funcionar y verificarse sin depender de un commit posterior.

## Ejemplos de redacción

Los ejemplos son ilustrativos. El contexto real sale del issue, su proyecto o el usuario.

**Este es el registro buscado.** El contexto va de lo general a lo particular y termina con lo que queremos hacer y por qué:

```markdown
## Contexto

Estamos construyendo el onboarding digital para que los comercios suban sus documentos sin intercambiar correos con nuestro equipo.

Hoy cada paso acepta un solo archivo por documento. Un comercio con una escritura dividida en varios archivos no puede subirla completa.

Queremos permitir varios archivos solo en los documentos que lo necesitan. Así resolvemos este caso sin cambiar los pasos que ya funcionan.

## ¿Qué hay de nuevo?

- [x] Agregué el flag `multi` (default `false`) en `Onboarding::DocumentSlot`
- [x] Eliminé el índice único `(onboarding_step_id, slot_key)` y su validación
- [x] Expuse `documents[]` por slot en dashboard y mantuve `document` por compatibilidad

## Consideraciones
NA
```

Para un fix pequeño bastan dos párrafos y un cambio. El segundo une lo que queremos hacer con su justificación. Por ejemplo:

```markdown
## Contexto

El dashboard permite consultar el detalle de cada invoice, incluido su customer. Si ese customer ya no existe, la consulta falla y no se puede ver la invoice.

Queremos mostrar la invoice igual, porque el resto de sus datos sigue siendo válido.

## ¿Qué hay de nuevo?

- [x] Devuelvo `null` como customer cuando no existe.
```

No agregar más bullets para alcanzar una cantidad.

Si la validación aporta contexto sobre el comportamiento, la sección opcional puede decir:

```markdown
## Pruebas

- Probé cargar dos documentos en un slot multi. Ambos siguen visibles al recargar.
```

El resultado es ilustrativo; solo incluirlo cuando esa comprobación se haya realizado.

Otro ejemplo, si se verificó mediante tests automatizados: «Reintentar un pago completado conserva un único cobro». Describe la garantía relevante; omite el número de tests, sus archivos y resultados de Sorbet o rubyfmt.

**Esto es corto pero enredado.** Supone que el lector conoce el proyecto y junta problema, solución y nombres internos en una frase:

```markdown
Para habilitar multi-file por slot había que hacer unos tweaks al modelo y a los templates, dado el índice único por `slot_key`.
```

Acortar más no lo arregla. Hay que separar las ideas como en el primer ejemplo.
