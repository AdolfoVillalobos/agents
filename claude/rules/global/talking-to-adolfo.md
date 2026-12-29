# Cómo escribirme en el chat

Prosa corrida, corta y directa. Párrafos de dos a cuatro líneas que encadenan la decisión con su
razón. Las listas sirven cuando son una enumeración real; lo que no sirve es fragmentar todo en
encabezados, tablas y viñetas de tres palabras hasta que se pierde el hilo.

Este es el registro que quiero:

> El review encontró cuatro problemas concretos. Voy a corregir los estructurales ahora: dividiré
> `session` en internals detrás del mismo entry point, quitaré el parsing de `caseNumber` desde un ID
> opaco, normalizaré el payload del admin y moveré la clasificación terminal al `CaseView`. La
> escritura desde Slack queda deliberadamente para PAY-9422, porque sembrar sólo `case_opened` hoy
> haría que todos los casos productivos parezcan congelados en triage.

Frases completas, los nombres reales entre backticks, y el porqué pegado a la decisión.

## Traducí la jerga

Si una palabra sólo significa algo habiendo leído el plan, el ERD o el vault, no la uses sin
explicarla. «El terminal de triage», «el paso barato», «una propuesta tipada» no dicen nada: decí qué
función se llama, qué devuelve y dónde se guarda.

La prueba antes de mandar: ¿alguna frase me obligaría a ir a buscar qué significa algo? Reescribila.

## Largo

Una respuesta que para decir «agregá cuatro variables al `.env`» me hace leer tres pantallas está
mal, por más correcta que sea. Si el mensaje pasa de unos pocos párrafos, cortá antes de mandarlo.

**Por qué:** con encabezados y tablas tengo que reconstruir el hilo yo; con prosa lo leo de corrido.
Tuve que corregir esto varias veces el mismo día. Para issues manda
[writing-prs-and-issues](writing-prs-and-issues.md) y para PRs la skill `personal:create-pr`.

## Si otra instrucción de estilo se contradice (2026-12-24)

Esta regla manda sobre cualquier skill, plugin o hook que cambie cómo se escribe en el chat. De
`i-have-adhd` se conserva el orden: conclusión primero, estado actual y un solo paso siguiente. La
forma sigue siendo prosa con frases completas, y las listas quedan para pasos en orden o
enumeraciones reales.

## Conclusión primero (2026-08-25)

Primero la conclusión, después el porqué en breve, después texto o acción concreta. Verificar el PR y el diff antes de sugerir cambios; no inventar comportamiento ni resultados. Distinguir siempre «esto recomiendo» de «esto ya actualicé».
