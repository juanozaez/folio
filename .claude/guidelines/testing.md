# Pruebas

## Principios

- Organiza pruebas por comportamiento y nivel de integración, no una clase de prueba por cada tipo de producción.
- Nombra cada prueba por el resultado observable que verifica.
- Comprueba resultados y efectos visibles por el puerto, no detalles privados de implementación.
- Usa datos de prueba válidos por defecto y constructores/fábricas con nombres descriptivos. Define explícitamente los valores relevantes y evita aleatoriedad que dificulte reproducir fallos.
- Al añadir una regla, añade la prueba en la capa que posee esa regla; evita repetir una misma prueba en todos los niveles.

## Pruebas de dominio y aplicación

- Mantén las pruebas de cada agregado en `Packages/<Aggregate>/Tests/<Aggregate>Tests/` con Swift Testing, organizadas en las carpetas:
  - `Behaviour/`: pruebas de invariantes de dominio y casos de uso (por ejemplo, `SearchPositionTests`).
  - `Integration/`: pruebas de adaptadores e infraestructura.
  - `Acceptance/`: pruebas de flujo completo.
  - `Shared/`: utilidades y fábricas/Object Mothers compartidos (por ejemplo, `PositionMother`).
- Prueba invariantes directamente sobre tipos de dominio y resultados de casos de uso a través de sus puertos.
- Usa implementaciones falsas en memoria para los puertos. No arranques GRDB, red ni SwiftUI para verificar reglas de negocio.
- Abarca el camino exitoso y los límites/reglas de negocio relevantes. Comprueba el estado resultante y los efectos visibles, por ejemplo, que una operación se guardó.

## Pruebas de integración

- Añade pruebas de integración para adaptadores GRDB: mapeo, consultas, restricciones de almacenamiento y migraciones sobre una base SQLite temporal.
- Prueba importación CSV y proveedores de precios en sus límites, simulando archivos o respuestas externas sin depender de servicios en vivo.
- Mantén cada prueba enfocada en el límite externo que verifica.

## Pruebas de interfaz

- Usa pruebas de interfaz para comportamientos propios de SwiftUI y accesibilidad que no puedan verificarse de forma fiable en el paquete de agregado o en integración.
- Evita probar detalles visuales internos cuando una prueba de dominio, aplicación o adaptador pueda verificar el comportamiento necesario.

## Mantenimiento

- Al cambiar límites o decisiones arquitectónicas, actualiza la documentación correspondiente.
- La separación entre pruebas unitarias de comportamiento, integración de adaptadores y pruebas de flujo se inspira en `/Users/juanlu/Dev/OLA/ola-backend-tribe/.ai/guidelines/testing.md`; no se trasladan sus frameworks ni estructura de backend.
