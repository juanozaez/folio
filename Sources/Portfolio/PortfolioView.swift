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
        .frame(minWidth: 900, minHeight: 560)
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
        VStack(alignment: .leading, spacing: 24) {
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
        HStack(alignment: .top, spacing: 16) {
            summaryCard(
                "Invertido",
                systemImage: "banknote",
                amount: model.totals?.investedInEUR,
                caption: "Capital inicial"
            )
            summaryCard(
                "Cash",
                systemImage: "creditcard",
                amount: model.totals?.cashInEUR,
                caption: "Disponible para invertir"
            )
            summaryCard(
                "Valor",
                systemImage: "chart.line.uptrend.xyaxis",
                amount: model.totals?.valueInEUR,
                performance: model.totals?.performance
            )
        }
    }

    private func summaryCard(
        _ title: String,
        systemImage: String,
        amount: Decimal?,
        caption: String? = nil,
        performance: Performance? = nil
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: systemImage)
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
                Text(title)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                Spacer(minLength: 8)
                if let performance {
                    performanceBadge(performance)
                }
            }

            Text(formatAmount(amount, currencyCode: Cash.currencyCode))
                .font(.title2.weight(.semibold))
                .monospacedDigit()

            if let caption {
                Text(caption)
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(.background, in: RoundedRectangle(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(Color.primary.opacity(0.1))
        }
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
                Button(action: reload) {
                    Label("Recargar", systemImage: "arrow.clockwise")
                }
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
                    columnHeader("Rendimiento", alignment: .trailing)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.primary.opacity(0.035))

                ForEach(model.summaries) { summary in
                    positionRow(summary)
                }
            }
            .background(.background, in: RoundedRectangle(cornerRadius: 10))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(Color.primary.opacity(0.1))
            }
        }
    }

    private func positionRow(_ summary: PositionSummary) -> some View {
        HStack(spacing: 12) {
            HStack(spacing: 10) {
                companyIcon(for: summary.ticker)
                VStack(alignment: .leading, spacing: 2) {
                    Text(summary.ticker)
                        .fontWeight(.semibold)
                    Text(summary.companyName)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
                .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            amountCell(formatQuantity(summary.quantity))
            amountCell(formatAmount(summary.price, currencyCode: summary.currencyCode))
            amountCell(formatAmount(summary.priceInEUR, currencyCode: Cash.currencyCode))
            amountCell(formatAmount(summary.investedInEUR, currencyCode: Cash.currencyCode))
            amountCell(
                formatAmount(summary.valueInEUR, currencyCode: Cash.currencyCode),
                weight: .medium
            )
            performanceCell(summary.performance)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .overlay(alignment: .bottom) {
            Divider()
        }
        .accessibilityElement(children: .combine)
    }

    private func amountCell(_ text: String, weight: Font.Weight = .regular) -> some View {
        Text(text)
            .fontWeight(weight)
            .monospacedDigit()
            .lineLimit(1)
            .frame(maxWidth: .infinity, alignment: .trailing)
    }

    private func performanceCell(_ performance: Performance?) -> some View {
        Group {
            if let performance {
                percentageBadge(performance)
            } else {
                Text("—")
                    .foregroundStyle(.secondary)
            }
        }
        .lineLimit(1)
        .frame(maxWidth: .infinity, alignment: .trailing)
    }

    private func performanceBadge(_ performance: Performance) -> some View {
        HStack(spacing: 8) {
            percentageBadge(performance)
            Text(formatSignedAmount(performance.amount, currencyCode: Cash.currencyCode))
                .font(.callout.weight(.medium))
                .monospacedDigit()
                .foregroundStyle(performanceColor(performance))
        }
    }

    private func percentageBadge(_ performance: Performance) -> some View {
        Text(formatSignedPercentage(performance.percentage))
            .font(.callout.weight(.medium))
            .monospacedDigit()
            .foregroundStyle(performanceColor(performance))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(performanceColor(performance).opacity(0.14), in: Capsule())
    }

    private func performanceColor(_ performance: Performance) -> Color {
        performance.isGain ? .green : .red
    }

    private func companyIcon(for ticker: String) -> some View {
        Text(String(ticker.prefix(2)))
            .font(.caption.weight(.bold))
            .foregroundStyle(.secondary)
            .frame(width: 30, height: 30)
            .background(Color.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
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
        quantity.formatted(.number.locale(Self.spanish).precision(.fractionLength(0...2)))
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
        let formatted = amount.formatted(.number.locale(Self.spanish).precision(.fractionLength(2)))
        return "\(formatted) \(symbol)"
    }

    private func formatSignedAmount(_ amount: Decimal, currencyCode: String) -> String {
        let formatted = formatAmount(abs(amount), currencyCode: currencyCode)
        return amount < .zero ? "-\(formatted)" : "+\(formatted)"
    }

    private func formatSignedPercentage(_ percentage: Decimal) -> String {
        let formatted = percentage.formatted(.number.locale(Self.spanish).precision(.fractionLength(2)))
        return percentage < .zero ? "\(formatted)%" : "+\(formatted)%"
    }

    private static let spanish = Locale(identifier: "es_ES")

    private func reload() {
        model.reload()
    }
}
