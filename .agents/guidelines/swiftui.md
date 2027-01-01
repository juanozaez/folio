# SwiftUI

- Keep views declarative and focused on presenting state and sending actions. Extract a view into a `View` type when it has its own identity, reuse or complexity.
- Do not put business rules, database access or network calls in `body`.
- Use `@State` for local state and Observation (`@Observable`, `@Environment`, `@Bindable`) for shared presentation state when needed. Do not create a view model per screen by default.
- Inject dependencies explicitly from the composition root; avoid global singletons.
- Give a clear owner to navigation, selection, window and sheet presentation, and loading and error states. Avoid side effects during rendering.
- Prefer semantic, accessible controls (`Button`, `Picker`, `TextField`) and APIs available in macOS 14.
- Include accessibility labels and empty, loading and error states.
- Follow the project design system. Reuse style and spacing tokens instead of duplicating values in views.
- Format amounts with the currency and precision appropriate to the context.
