# Dominio financiero y persistencia

- Protege invariantes financieras en tipos y operaciones del dominio; no calcules importes, cantidades, dividendos ni rendimientos en vistas.
- Usa `Decimal` para importes y cálculos monetarios. No uses `Double` para dinero ni redondees pasos intermedios sin una regla acordada.
- Modela moneda y precisión de presentación explícitamente. Registra dividendos bruto, retención y neto; el neto aumenta el efectivo. La reinversión es una compra aparte.
- No añadas asignación de lotes ni cálculo fiscal fuera del alcance acordado. El rendimiento parte de posiciones iniciales al 1 de enero de 2026 y de las operaciones posteriores.
- SQLite local es la fuente principal de datos. GRDB es un detalle del adaptador de persistencia; ese adaptador posee migraciones versionadas e incrementales.
- CSV es un formato de intercambio, no una copia de seguridad completa de la base.
- Mantén almacenamiento, red, proveedor y caché de precios detrás de puertos pequeños.
- No decidas por tu cuenta asuntos pendientes de producto, como tratamiento de acciones corporativas, proveedor/frecuencia de precios o estrategia de backup.
