# Arquitectura

## Comentarios en código

- No añadas comentarios al código de producción ni a las pruebas, incluidos comentarios de documentación. Expresa la intención con nombres y estructura.

## DDD

- Mantén Folio como monolito modular y organiza sus paquetes en los límites de agregado: `Packages/<Aggregate>` (por ejemplo, `Packages/Position`).
- Dentro de cada paquete, organiza el código por las capas `Domain/`, `Application/` e `Infrastructure/`. Coloca los puertos/repositorios en `Domain/` (sin carpeta `Application/Ports/`) y agrupa los casos de uso en `Application/<Action>/` (por ejemplo, `Application/Search/SearchPositions.swift`). No conviertas cada carpeta interna en otro paquete o módulo Swift.
- Modela conceptos del negocio con nombres propios de Folio. Las entidades y tipos de valor protegen sus invariantes y exponen operaciones con significado; evita modelos de dominio que sean solo datos con reglas repartidas por los casos de uso.
- Coloca cada regla junto al concepto que puede garantizarla: en un tipo de valor si valida un valor aislado, en una entidad/agregado si depende de su estado y en el caso de uso si coordina datos o políticas de varios objetos.
- Valida en la entrada la forma y sintaxis de datos externos. Las reglas que determinan si una operación es válida para el negocio deben expresarse en el paquete del agregado y no duplicarse en la interfaz o en el adaptador de persistencia.
- Usa tipos de valor cuando aporten significado, validación o seguridad de tipos (por ejemplo, moneda o identificadores). No envuelvas automáticamente cada `String`, número o fecha; la abstracción debe proteger una regla o aclarar un concepto.
- Prefiere valores inmutables y transiciones explícitas que produzcan un estado actualizado. Centraliza la creación de estados válidos con inicializadores o fábricas apropiadas a los tipos Swift.
- Mantén los errores de dominio independientes de SwiftUI, GRDB y proveedores. Traduce errores de dominio al estado o mensaje adecuado en el límite de presentación.

## Capas

### Dominio

- `Packages/<Aggregate>/` contiene el dominio, los casos de uso, sus puertos y adaptadores en memoria del agregado; no debe depender de SwiftUI, AppKit, GRDB ni proveedores externos.
- Organiza cada paquete de agregado en `Domain/`, `Application/` e `Infrastructure/` dentro de `Sources/<Aggregate>/`. Los puertos/repositorios que consume aplicación viven en `Domain/`.
- Protege las invariantes financieras en el dominio; no calcules importes, cantidades, dividendos ni rendimientos en vistas o adaptadores.

### Aplicación

- Cada caso de uso representa una intención del usuario o una operación del sistema y coordina el dominio con los puertos necesarios.
- Mantén fuera de los casos de uso el formato de pantalla y los detalles SQL, HTTP o CSV.
- Mantén las transacciones en el límite de aplicación/persistencia que pueda garantizar atomicidad. Una operación con varios cambios persistentes no debe dejar un estado parcial.

### Infraestructura

- `FolioApp/Infrastructure/` contiene adaptadores para GRDB/SQLite, importación CSV y proveedor/caché de precios.
- Los adaptadores implementan los puertos de los paquetes de agregado y traducen entre el lenguaje de Folio y los formatos de almacenamiento o proveedores externos.
- Si un proveedor externo tiene conceptos incompatibles con Folio, tradúcelos en el adaptador y no los propagues al dominio.
- GRDB es un detalle del adaptador de persistencia; ese adaptador posee migraciones versionadas e incrementales.

### Presentación

- `FolioApp/` contiene la presentación SwiftUI y el punto de composición.
- Swift Charts pertenece a presentación. Usa AppKit desde la app solo cuando SwiftUI no cubra una capacidad nativa necesaria.
- La app debe poder consultar la cartera y registrar operaciones sin conexión.

## Puertos y adaptadores

- Mantén los puertos orientados a la capacidad que consume cada caso de uso. Evita interfaces grandes de tipo servicio universal.
- No filtres nombres ni tipos de GRDB, SwiftUI, AppKit o proveedores externos a través de los paquetes de agregado.
- Aísla almacenamiento, red, importación, proveedor y caché de precios detrás de puertos pequeños.
- La dirección de dependencias va desde la app y sus adaptadores hacia el paquete del agregado; dominio y aplicación no conocen detalles externos.

## Clean Architecture

- Aplica la regla de dependencias hacia el dominio: presentación e infraestructura pueden depender de un paquete de agregado; ese paquete nunca importa ni conoce la app, GRDB, SwiftUI o servicios externos.
- Empieza cada capacidad con lo mínimo que necesite: una intención/caso de uso, sus puertos, un adaptador cuando haya una integración concreta y una entrada de presentación. No añadas protocolos o capas sin un motivo de cambio o prueba.
- Mantén cada caso de uso centrado en una operación del negocio. Si acumula flujos independientes, divídelos por intención y compónlos desde el nivel de aplicación.
- Define contratos de persistencia/lectura en `Domain/` y sus implementaciones en `Infrastructure/`. Los contratos reciben y devuelven tipos de dominio, no filas GRDB, DTO de red ni modelos CSV.
- Convierte filas, respuestas del proveedor y registros CSV a tipos de Folio en el adaptador correspondiente. Mantén esas conversiones deterministas y prueba entradas inválidas y límites.
- Inyecta los puertos en casos de uso y estado de presentación. La construcción de implementaciones concretas pertenece al composition root.
- Presentación expresa intención del usuario, invoca casos de uso y transforma sus resultados en estado de vista. No importa ni llama directamente a repositorios concretos.
- Propaga cancelación a través de tareas asíncronas. Cancela trabajo ligado a una vista cuando deja de ser relevante y comprueba cancelación antes de cálculos largos cuando sea necesario.
- Si una pantalla o capacidad es pequeña, conserva una ruta directa y simple dentro de estos límites; no introduzcas capas ceremoniales hasta que haya lógica, variación o pruebas que las justifiquen.

## Anti-corruption layers

- Trata cada integración externa como una frontera: convierte sus modelos, errores y convenciones al lenguaje de Folio dentro de su adaptador.
- No expongas tipos del proveedor en contratos del paquete de agregado ni permitas que una decisión de un proveedor se convierta en una regla de dominio por accidente.
- Para datos importados, separa errores de formato/estructura de los errores de negocio y conserva suficiente contexto para informar qué fila o valor no pudo procesarse.

## Composition root e inyección

- La app es el único composition root: construye implementaciones concretas y las inyecta en casos de uso y presentación.
- Prefiere dependencias explícitas a singletons globales o búsquedas ocultas de servicios.
- Mantén tipos enfocados, acceso `internal` por defecto y expón desde cada paquete solo los contratos que la app necesita.

## Swift y concurrencia

- Respeta Swift 6 y macOS 14. Comprueba disponibilidad para API posteriores.
- Prefiere `async`/`await` y aislamiento de actor explícito para estado mutable compartido. El estado de interfaz pertenece al actor principal; no bloquees el hilo principal con I/O o cálculos costosos.
- Cruza límites de concurrencia con valores `Sendable`. Justifica y documenta cualquier `@unchecked Sendable`.

## Decisiones de Folio

- SQLite local es la fuente principal de datos; la app debe funcionar sin conexión para consultar la cartera y registrar operaciones.
- CSV es un formato de intercambio, no una copia de seguridad completa de la base.
- No añadas dependencias externas a los paquetes de agregado ni resuelvas decisiones de producto o finanzas con suposiciones técnicas.
- Consulta la nota del proyecto `Folio/Arquitectura y Stack` para decisiones y límites de producto vigentes.

## Referencias

- Principios de Clean Architecture adaptados de [swift-architecture-skill: clean-architecture.md](https://github.com/efremidze/swift-architecture-skill/blob/main/swift-architecture-skill/references/clean-architecture.md). Se ajustaron a los límites y nombres de Folio; no se copió el documento literalmente.
- Prácticas DDD y hexagonales adaptadas de `/Users/juanlu/Dev/OLA/ola-backend-tribe/.ai/guidelines/architecture.md`; se excluyen convenciones específicas de Kotlin, Spring, HTTP y estructura de backend.
