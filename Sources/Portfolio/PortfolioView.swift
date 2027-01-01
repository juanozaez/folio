import CashDeposit
import NewCashDeposit
import NewTransaction
import Position
import SwiftUI
import Transaction

@MainActor
public struct PortfolioView: View {
    @StateObject private var model: PortfolioPresentationModel
    @State private var isPresentingNewTransaction = false
    @State private var isPresentingNewDeposit = false

    public init(
        loadPositions: SearchPositions,
        addTransaction: AddTransaction,
        calculateCash: CalculateCash,
        addCashDeposit: AddCashDeposit
    ) {
        _model = StateObject(
            wrappedValue: PortfolioPresentationModel(
                loadPositions: loadPositions,
                addTransaction: addTransaction,
                calculateCash: calculateCash,
                addCashDeposit: addCashDeposit
            )
        )
    }

    public var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    header
                    sampleNotice

                    if model.positions.isEmpty && !model.hasLoadedPortfolio {
                        loadingState
                    } else if model.positions.isEmpty {
                        emptyState
                    } else {
                        positionsSection
                    }
                    Spacer(minLength: 0)
                }
                .padding(32)
                .frame(maxWidth: .infinity, minHeight: proxy.size.height, alignment: .topLeading)
            }
        }
        .frame(minWidth: 760, minHeight: 520)
        .background(Color(nsColor: .windowBackgroundColor))
        .task {
            model.reload()
        }
        .sheet(isPresented: $isPresentingNewTransaction) {
            NewTransactionView { input in
                try await model.add(input)
            }
        }
        .sheet(isPresented: $isPresentingNewDeposit) {
            NewCashDepositView { input in
                try await model.addDeposit(input)
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(alignment: .top, spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Cartera")
                        .font(.largeTitle.weight(.semibold))
                    Text("Una vista de tus posiciones")
                        .foregroundStyle(.secondary)
                }
                .accessibilityElement(children: .combine)

                Spacer(minLength: 16)

                HStack(spacing: 10) {
                    Button {
                        isPresentingNewDeposit = true
                    } label: {
                        Label("Añadir ingreso", systemImage: "arrow.down.circle")
                    }

                    Button {
                        isPresentingNewTransaction = true
                    } label: {
                        Label("Añadir transacción", systemImage: "plus")
                    }
                    .buttonStyle(.borderedProminent)
                }
            }

            totalsBar
        }
    }

    private var totalsBar: some View {
        HStack(alignment: .top, spacing: 20) {
            totalSummary("Invertido", amount: model.totals?.investedInEUR)
                .frame(maxWidth: .infinity, alignment: .leading)
            Divider()
            totalSummary("Cash", amount: model.totals?.cashInEUR)
                .frame(maxWidth: .infinity, alignment: .leading)
            Divider()
            totalSummary("Valor", amount: model.totals?.valueInEUR)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(16)
        .background(.background, in: RoundedRectangle(cornerRadius: 10))
        .overlay {
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(Color.primary.opacity(0.1))
        }
    }

    private func totalSummary(_ title: String, amount: Decimal?) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.callout)
                .foregroundStyle(.secondary)
            Text(formatAmount(amount, currencyCode: Cash.currencyCode))
                .font(.title3.weight(.semibold))
                .monospacedDigit()
        }
        .accessibilityElement(children: .combine)
    }

    private var sampleNotice: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "info.circle.fill")
                .foregroundStyle(.blue)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text("Datos de ejemplo")
                    .font(.headline)
                Text("Cifras ficticias. No son cotizaciones actuales ni datos de una cartera real.")
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.blue.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
        .accessibilityElement(children: .combine)
    }

    private var loadingState: some View {
        VStack(spacing: 12) {
            ProgressView()
                .controlSize(.small)
                .accessibilityHidden(true)
            Text("Cargando la cartera…")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(24)
        .accessibilityElement(children: .combine)
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "chart.pie")
                .font(.system(size: 32))
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
            Text("Todavía no hay posiciones")
                .font(.title2.weight(.medium))
            Text("Añade tu primera transacción para empezar a seguir tu cartera.")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 460)

            HStack(spacing: 10) {
                Button {
                    isPresentingNewTransaction = true
                } label: {
                    Text("Añadir transacción")
                        .frame(width: 190)
                }
                .buttonStyle(.borderedProminent)

                if model.loadError != nil {
                    Button {
                        reload()
                    } label: {
                        Text("Reintentar")
                            .frame(width: 190)
                    }
                    .disabled(model.isLoading)
                }
            }
            .padding(.top, 8)

            if let loadError = model.loadError {
                Text(loadError)
                    .font(.callout)
                    .foregroundStyle(.red)
                    .accessibilityAddTraits(.updatesFrequently)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(24)
    }

    private var positionsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Text("Posiciones")
                    .font(.title2.weight(.semibold))
                Text("\(model.positions.count) posiciones")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                Spacer()
                Button("Recargar", action: reload)
                    .disabled(model.isLoading)
            }

            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    columnHeader("Empresa", alignment: .leading)
                    columnHeader("Cantidad", alignment: .trailing)
                    columnHeader("Precio", alignment: .trailing)
                    columnHeader("Precio €", alignment: .trailing)
                    columnHeader("Invertido €", alignment: .trailing)
                    columnHeader("Valor €", alignment: .trailing)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.primary.opacity(0.035))

                ForEach(model.positions) { position in
                    HStack(spacing: 12) {
                        HStack(spacing: 10) {
                            companyIcon(for: position.ticker)
                            Text(position.ticker)
                                .fontWeight(.semibold)
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        Text(formatQuantity(position.quantity))
                            .lineLimit(1)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                        Text(formatAmount(position.currentPrice, currencyCode: position.currencyCode))
                            .lineLimit(1)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                        Text(formatAmount(position.currentPriceInEUR, currencyCode: Cash.currencyCode))
                            .lineLimit(1)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                        Text(formatAmount(position.investedInEUR, currencyCode: Cash.currencyCode))
                            .lineLimit(1)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                        Text(formatAmount(position.positionValueInEUR, currencyCode: Cash.currencyCode))
                            .fontWeight(.medium)
                            .lineLimit(1)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .overlay(alignment: .bottom) {
                        Divider()
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            .background(.background, in: RoundedRectangle(cornerRadius: 10))
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(Color.primary.opacity(0.1))
            }

            Text("Los datos de ejemplo se mantienen iguales cada vez que recargas.")
                .font(.callout)
                .foregroundStyle(.secondary)
        }
    }

    private func companyIcon(for ticker: String) -> some View {
        Text(String(ticker.prefix(2)))
            .font(.caption.weight(.bold))
            .foregroundStyle(.secondary)
            .frame(width: 28, height: 28)
            .background(Color.primary.opacity(0.08), in: Circle())
            .accessibilityHidden(true)
    }

    private func columnHeader(_ title: String, alignment: HorizontalAlignment) -> some View {
        Text(title)
            .font(.callout.weight(.medium))
            .foregroundStyle(.secondary)
            .lineLimit(1)
            .frame(maxWidth: .infinity, alignment: alignment == .leading ? .leading : .trailing)
    }

    private func formatQuantity(_ quantity: Decimal) -> String {
        quantity.formatted(.number.locale(Locale(identifier: "es_ES")).precision(.fractionLength(0...2)))
    }

    private func formatAmount(_ amount: Decimal?, currencyCode: String) -> String {
        guard let amount else {
            return "—"
        }
        let symbol: String
        switch currencyCode.uppercased() {
        case "USD":
            symbol = "$"
        case "EUR":
            symbol = "€"
        default:
            symbol = currencyCode
        }
        return "\(amount.formatted(.number.locale(Locale(identifier: "es_ES")).precision(.fractionLength(2)))) \(symbol)"
    }

    private func reload() {
        model.reload()
    }
}
