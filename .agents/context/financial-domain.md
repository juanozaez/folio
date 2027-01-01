# Financial domain and persistence

- Protect financial invariants in domain types and operations; do not compute amounts, quantities, dividends or returns in views.
- Keep amounts in `Decimal` and convert them to EUR with the reference exchange rate without rounding; round only when the presentation formats the value, to two decimals.
- Use `Decimal` for amounts and monetary calculations. Do not use `Double` for money, and do not round intermediate steps without an agreed rule.
- Model currency and display precision explicitly. Record gross dividend, withholding and net; the net increases cash. Reinvestment is a separate purchase.
- The portfolio summary uses three EUR totals. `Invertido` is every `CashDeposit` added up. `Cash` is the deposits minus every purchase converted to EUR, whatever its currency. `Valor` is the market value of the positions in EUR plus the cash.
- Do not add lot assignment or tax calculation beyond the agreed scope. Returns start from initial positions as of 1 January 2026 and from later transactions.
- Local SQLite is the primary data source. GRDB is a detail of the persistence adapter; that adapter owns versioned, incremental migrations.
- CSV is an exchange format, not a complete backup of the database.
- Keep storage, network, provider and price cache behind small ports.
- Do not decide pending product matters on your own, such as corporate action treatment, price provider or frequency, or backup strategy.
