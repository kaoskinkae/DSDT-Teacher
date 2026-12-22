![DSDT-Teacher](Screenshots/Header.svg)

# DSDT-Teacher

**¿Qué cambió en mi DSDT y por qué?** Este prototipo para macOS permite estudiar un diagnóstico de iASL, ver cómo se escribe una propuesta y decidir si merece la pena aceptarla.

![Lección de ejemplo con el original en rojo y la propuesta en verde](Screenshots/Lesson.png)

## ¿Seguimos con las auditorías de DSDT ya preparados?

El siguiente paso que proponemos a la comunidad es comparar la tabla original de un equipo con una versión preparada por terceros para ese mismo equipo. La auditoría debería explicar qué se añadió, eliminó o modificó, qué efecto se busca y qué falta comprobar.

Por ejemplo, si un parche cambia una llamada a un método, el informe debería mostrar ambas versiones, localizar la definición del método en las tablas ACPI disponibles y señalar si hay evidencia suficiente para justificar el cambio. Si falta una SSDT, esa duda debe quedar visible.

**La auditoría todavía es una propuesta.** Hemos pausado el desarrollo para escuchar a la comunidad. [Cuéntanos qué revisarías primero](https://github.com/kaoskinkae/DSDT-Teacher/issues/new) y qué información necesitarías para decidir si conservar un cambio. Puedes describir el caso sin publicar tablas privadas ni identificadores del equipo.

## Prueba la primera lección

Necesitas macOS, las herramientas de desarrollo de Apple con Swift y MaciASL instalado en `/Applications/MaciASL.app`. La aplicación utiliza su compilador `Contents/MacOS/iasl-stable`. Desde la raíz del proyecto ejecuta lo siguiente.

```sh
bash Fuente/build.sh
open DSDT-Teacher.app
```

1. Pulsa **Abrir original** y elige [Examples/Lesson.dsl](Examples/Lesson.dsl). Es un ejemplo ficticio con errores intencionados para practicar.
2. Pulsa **Primer error**. En **¿Por qué?** puedes leer la explicación en español, inglés, francés, italiano, alemán o portugués.
3. Pulsa **Probar cambio**. Ajusta la velocidad, pausa la escritura o repite la propuesta. El original permanece a la izquierda.
4. **Descartar** restaura la copia. **Aceptar cambio** actualiza el panel izquierdo en memoria. Usa **Guardar copia** para conservar el trabajo en otro archivo.

El profesor da prioridad a los errores en rojo. Cuando ya no quedan errores, presenta las advertencias en amarillo. Puedes marcar una advertencia revisada en azul durante la sesión sin eliminar código.

## Límites de esta prueba

La lección guiada reconoce un caso concreto de `GPLD`. Prueba una llamada con dos argumentos aunque el ejemplo declara un entero. Que desaparezca un error de sintaxis no confirma que la llamada sea correcta. El ejemplo es exclusivamente didáctico. No lo instales en tu equipo.

## English

DSDT-Teacher is a macOS teaching prototype. Open the fictional sample above, inspect the first iASL error and replay a proposed edit before accepting or discarding it. Only one guided pattern is implemented. The example is intentionally invalid and must never be deployed.

**Should we build an audit mode for pre-patched DSDTs?** We would compare the original and modified tables from the same machine, explain each edit and flag missing evidence. Development is paused while we gather [community feedback](https://github.com/kaoskinkae/DSDT-Teacher/issues/new).

Created by [kaoskinkae](https://github.com/kaoskinkae) with coding assistance from Codex.
