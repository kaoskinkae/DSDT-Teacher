![DSDT-Teacher](Screenshots/Header.svg)

![En construcción · Versión 0.1 en desarrollo](Screenshots/Construction.svg)

# DSDT-Teacher

**[Descargar DSDT-Teacher 0.1 Beta · Mac Intel](https://github.com/kaoskinkae/DSDT-Teacher/releases/download/v0.1-beta/DSDT-Teacher-0.1.zip)** · [Notas y requisitos](https://github.com/kaoskinkae/DSDT-Teacher/releases/tag/v0.1-beta)

Requiere MaciASL. Firma local, sin notarización. Incluye revisión de errores y advertencias en DSDT y sugerencias de revisión manual para SSDT. Prueba [SSDT-Review.dsl](Examples/SSDT-Review.dsl) con el botón **Analizar**.

**¿Qué cambió en mi DSDT y por qué?** Este prototipo para macOS permite estudiar un diagnóstico de iASL, ver cómo se escribe una propuesta y decidir si merece la pena aceptarla.

![Lección de ejemplo con el original en rojo y la propuesta en verde](Screenshots/Lesson.png)

## ¿Te ayuda a aprender? ¿Lo aplicarías a los SSDT?

Aunque ya no edites el DSDT completo, nos interesa tu opinión. [Prueba la primera lección](#prueba-la-primera-lección) y mira si, al terminar, puedes explicar con tus palabras **por qué se propone el cambio y qué comprobarías antes de aceptarlo**.

Podríamos ampliar las lecciones del profesor para revisar y mejorar SSDT. Por ejemplo, una lección podría mostrar cómo comprobar si la ruta de un dispositivo coincide con la del equipo y qué pasaría si apuntara a otro lugar.

**[Deja tu opinión en el debate de la comunidad](https://github.com/kaoskinkae/DSDT-Teacher/issues/1)**. ¿Qué parte de la explicación mejorarías? ¿Qué caso de SSDT te gustaría resolver paso a paso?

[English · Share your feedback on the lesson and SSDT support](https://github.com/kaoskinkae/DSDT-Teacher/issues/1)

## Otra propuesta para la comunidad · Auditorías de DSDT ya preparados

Otra posibilidad es comparar la tabla original de un equipo con una versión preparada por terceros para ese mismo equipo. La auditoría debería explicar qué se añadió, eliminó o modificó, qué efecto se busca y qué falta comprobar.

Por ejemplo, si un parche cambia una llamada a un método, el informe debería mostrar ambas versiones, localizar la definición del método en las tablas ACPI disponibles y señalar si hay evidencia suficiente para justificar el cambio. Si falta una SSDT, esa duda debe quedar visible.

**La auditoría todavía es una propuesta.** Seguimos recogiendo propuestas de la comunidad. [Cuéntanos qué revisarías primero](https://github.com/kaoskinkae/DSDT-Teacher/issues/1) y qué información necesitarías para decidir si conservar un cambio. Puedes describir el caso sin publicar tablas privadas ni identificadores del equipo.

## Prueba la primera lección

Necesitas macOS, las herramientas de desarrollo de Apple con Swift y MaciASL instalado en `/Applications/MaciASL.app`. La aplicación utiliza su compilador `Contents/MacOS/iasl-stable`. Desde la raíz del proyecto ejecuta lo siguiente.

```sh
bash Fuente/build.sh
open DSDT-Teacher.app
```

1. Pulsa **Abrir original** y elige [Examples/DSDT-Lesson.dsl](Examples/DSDT-Lesson.dsl). Es un ejemplo ficticio con errores intencionados para practicar.
2. Pulsa **Analizar**. En **¿Por qué?** puedes leer la explicación en español, inglés, francés, italiano, alemán o portugués.
3. Pulsa **Probar cambio**. Ajusta la velocidad, pausa la escritura o repite la propuesta. El original permanece a la izquierda.
4. **Descartar** restaura la copia. **Aceptar cambio** actualiza el panel izquierdo en memoria. Usa **Guardar copia** para conservar el trabajo en otro archivo.

El profesor da prioridad a los errores en rojo. Cuando ya no quedan errores, presenta las advertencias en amarillo. Puedes marcar una advertencia revisada en azul durante la sesión sin eliminar código.

## Límites de esta prueba

La lección guiada reconoce un caso concreto de `GPLD`. Prueba una llamada con dos argumentos aunque el ejemplo declara un entero. Que desaparezca un error de sintaxis no confirma que la llamada sea correcta. El ejemplo es exclusivamente didáctico. No lo instales en tu equipo.

## English

DSDT-Teacher is a macOS teaching prototype. Open the fictional sample above, inspect the first iASL error and replay a proposed edit before accepting or discarding it. Only one guided pattern is implemented. The example is intentionally invalid and must never be deployed.

**Did the lesson help you explain the edit and decide what to verify?** Even if you no longer edit a full DSDT, we would like to know which SSDT you would like to review or improve step by step. SSDT lessons and audits of pre-patched DSDTs are both proposals. We would compare the original and modified tables from the same machine, explain each edit and flag missing evidence. Beta 0.1 includes manual SSDT review prompts. We welcome [community feedback](https://github.com/kaoskinkae/DSDT-Teacher/issues/1).

Created by [kaoskinkae](https://github.com/kaoskinkae) with coding assistance from Codex.
