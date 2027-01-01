import SwiftUI
import Transaction

@MainActor
public struct NewTransactionView: View {
    let onSave: @MainActor (NewTransactionInput) async throws -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var form = NewTransactionForm()
    @State private var fieldErrors: [NewTransactionField: String] = [:]
    @State private var saveError: String?
    @State private var isSaving = false

    public init(onSave: @escaping @MainActor (NewTransactionInput) async throws -> Void) {
        self.onSave = onSave
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Nueva transacción")
                .font(.title3.weight(.semibold))
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 8)

            Form {
                Picker("Tipo", selection: $form.operation) {
                    Text("Compra").tag(TransactionOperation.buy)
                    Text("Venta").tag(TransactionOperation.sell)
                }
                .pickerStyle(.segmented)

                TextField("Ticker", text: $form.ticker, prompt: Text("AAPL"))
                errorText(for: .ticker)

                DatePicker("Fecha", selection: $form.date, displayedComponents: .date)

                TextField("Cantidad", text: $form.quantity, prompt: Text("12"))
                errorText(for: .quantity)

                TextField("Precio", text: $form.price, prompt: Text("185,00"))
                errorText(for: .price)

                TextField("Divisa", text: $form.currencyCode, prompt: Text("USD"))
                errorText(for: .currencyCode)
            }
            .formStyle(.grouped)

            if let saveError {
                Text(saveError)
                    .font(.callout)
                    .foregroundStyle(.red)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 8)
            }

            Divider()

            HStack(spacing: 12) {
                Spacer()
                Button("Cancelar", role: .cancel) {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)

                Button("Guardar") {
                    save()
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.borderedProminent)
                .disabled(isSaving)
            }
            .padding(16)
        }
        .frame(width: 420, height: 480)
        .onChange(of: form) {
            fieldErrors = [:]
            saveError = nil
        }
    }

    @ViewBuilder
    private func errorText(for field: NewTransactionField) -> some View {
        if let error = fieldErrors[field] {
            Text(error)
                .font(.callout)
                .foregroundStyle(.red)
        }
    }

    private func save() {
        switch form.validate() {
        case .invalid(let errors):
            fieldErrors = errors
            saveError = nil
        case .ready(let input):
            fieldErrors = [:]
            saveError = nil
            isSaving = true
            Task {
                do {
                    try await onSave(input)
                    dismiss()
                } catch let error as TransactionError {
                    fieldErrors = Self.fieldErrors(for: error)
                    saveError = fieldErrors.isEmpty ? Self.saveErrorMessage : nil
                } catch {
                    saveError = Self.saveErrorMessage
                }
                isSaving = false
            }
        }
    }

    private static let saveErrorMessage = "No se pudo guardar la transacción. Inténtalo de nuevo."

    private static func fieldErrors(for error: TransactionError) -> [NewTransactionField: String] {
        switch error {
        case .tickerMustNotBeEmpty:
            [.ticker: "Introduce un ticker."]
        case .quantityMustBePositive:
            [.quantity: "La cantidad debe ser mayor que cero."]
        case .priceMustNotBeNegative:
            [.price: "El precio no puede ser negativo."]
        case .currencyCodeMustNotBeEmpty:
            [.currencyCode: "Introduce una divisa."]
        }
    }
}
