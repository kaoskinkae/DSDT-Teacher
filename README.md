![DSDT-Teacher](Screenshots/Header.svg)

![En construcción · Versión 0.1 en desarrollo](Screenshots/Construction.svg)

# DSDT-Teacher

**[Descargar DSDT-Teacher 0.1.2 Beta · Mac Intel](https://github.com/kaoskinkae/DSDT-Teacher/releases/download/v0.1.2-beta/DSDT-Teacher-0.1.2-compacta.zip)** · [Notas y requisitos](https://github.com/kaoskinkae/DSDT-Teacher/releases/tag/v0.1.2-beta)

Requiere MaciASL. Firma local, sin notarización. Incluye revisión de errores y advertencias en DSDT y sugerencias de revisión manual para SSDT. Prueba [SSDT-Review.dsl](Examples/SSDT-Review.dsl) con el botón **Analizar**.

**¿Qué cambió en mi DSDT y por qué?** Este prototipo para macOS permite estudiar un diagnóstico de iASL, ver cómo se escribe una propuesta y decidir si merece la pena aceptarla.

![Lección de ejemplo con el original en rojo y la propuesta en verde](Screenshots/Lesson.png)

## Los tres pilares de DSDT-Teacher

### 1. DSDT Cleaner · Corregir y aprender

Primero se revisan los errores 🔴 y después las advertencias 🟡. El objetivo es explicar cada cambio, aplicarlo con tu aprobación y volver a compilar hasta resolver todo lo que pueda justificarse. Si una advertencia debe conservarse, puedes marcarla en azul 🔵 sin borrar código.

**Disponible en parte en la beta 0.1.2.** Puedes analizar la tabla y editar la copia. La reproducción guiada se limita a determinados casos de `GPLD`, `SDSM` y `MDBG`.

### 2. DSDT Auditor · Comparar dos versiones del mismo equipo

**En proyecto.** A la izquierda irá el DSDT limpio de referencia y a la derecha el DSDT preparado por otra persona para el mismo equipo y versión de firmware. El informe mostrará qué se añadió, modificó o eliminó y qué efecto podría tener cada cambio.

Mediremos por separado las líneas de código ASL y, cuando ambas tablas compilen, el tamaño del AML en bytes. Verás la diferencia absoluta y porcentual. Una tabla más pequeña puede haber perdido funciones, así que también habrá que revisar qué se ha eliminado.

### 3. SSDT Analyzer · Revisar y mejorar SSDT

**Disponible en parte en la beta 0.1.2.** El programa señala rutas, referencias externas y otros puntos que conviene contrastar con el equipo. La revisión es manual. Queremos incorporar la detección de redundancias y enseñar cómo probar cada mejora antes de aceptarla.

## ¿Te ayuda a aprender? ¿Lo aplicarías a los SSDT?

Aunque ya no edites el DSDT completo, nos interesa tu opinión. [Prueba la primera lección](#prueba-la-primera-lección) y mira si, al terminar, puedes explicar con tus palabras **por qué se propone el cambio y qué comprobarías antes de aceptarlo**.

Podríamos ampliar las lecciones del profesor para revisar y mejorar SSDT. Por ejemplo, una lección podría mostrar cómo comprobar si la ruta de un dispositivo coincide con la del equipo y qué pasaría si apuntara a otro lugar.

**[Deja tu opinión en el debate de la comunidad](https://github.com/kaoskinkae/DSDT-Teacher/issues/1)**. ¿Qué parte de la explicación mejorarías? ¿Qué caso de SSDT te gustaría resolver paso a paso?

[English · Share your feedback on the lesson and SSDT support](https://github.com/kaoskinkae/DSDT-Teacher/issues/1)

## Prueba la primera lección

Necesitas macOS, las herramientas de desarrollo de Apple con Swift y MaciASL instalado en `/Applications/MaciASL.app`. La aplicación utiliza su compilador `Contents/MacOS/iasl-stable`. El ZIP de la beta ya incluye la aplicación y Sparkle. Si vienes de la 0.1, instala esta beta manualmente. Las siguientes actualizaciones se pueden buscar desde el menú DSDT-Teacher.

Para recompilar desde el ZIP descomprimido ejecuta lo siguiente. Si usas el repositorio, define antes `SPARKLE_DIR` con la ruta absoluta de la carpeta que contiene `Sparkle.framework`.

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

DSDT-Teacher is a macOS teaching prototype. Open the fictional sample above, inspect the first iASL error and replay a proposed edit before accepting or discarding it. Guided edits cover selected GPLD, SDSM and MDBG patterns. The example is intentionally invalid and must never be deployed.

**Did the lesson help you explain the edit and decide what to verify?** Even if you no longer edit a full DSDT, we would like to know which SSDT you would like to review or improve step by step. SSDT lessons and audits of pre-patched DSDTs are both proposals. We would compare the original and modified tables from the same machine, explain each edit and flag missing evidence. Beta 0.1.2 includes manual SSDT review prompts. We welcome [community feedback](https://github.com/kaoskinkae/DSDT-Teacher/issues/1).

Created by [kaoskinkae](https://github.com/kaoskinkae) with coding assistance from Codex.
