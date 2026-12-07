# SwiftUI

- Mantén las vistas declarativas y enfocadas en presentar estado y enviar acciones. Extrae una vista a un tipo `View` cuando tenga identidad, reutilización o complejidad propia.
- No pongas reglas de negocio, acceso a base de datos ni llamadas de red en `body`.
- Usa `@State` para estado local y Observation (`@Observable`, `@Environment`, `@Bindable`) para estado de presentación compartido cuando sea necesario. No crees un view model por pantalla por defecto.
- Inyecta dependencias explícitamente desde el composition root; evita singletons globales.
- Da un dueño claro a navegación, selección, presentación de ventanas/hojas y estados de carga y error. Evita efectos secundarios durante el renderizado.
- Prefiere controles semánticos y accesibles (`Button`, `Picker`, `TextField`) y APIs disponibles en macOS 14.
- Incluye etiquetas accesibles y estados vacíos, de carga y de error.
- Sigue el design system del proyecto. Reutiliza tokens de estilo y espaciado en vez de duplicar valores en las vistas.
- Formatea importes con moneda y precisión apropiadas al contexto.
