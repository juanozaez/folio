import CashDeposit
import SwiftUI

@MainActor
public struct NewCashDepositView: View {
    let onSave: @MainActor (NewCashDepositInput) async throws -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var form = NewCashDepositForm()
    @State private var fieldErrors: [NewCashDepositField: String] = [:]
    @State private var saveError: String?
    @State private var isSaving = false

    public init(onSave: @escaping @MainActor (NewCashDepositInput) async throws -> Void) {
        self.onSave = onSave
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Nuevo ingreso")
                .font(.title3.weight(.semibold))
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 8)

            Form {
                DatePicker("Fecha", selection: $form.date, displayedComponents: .date)

                TextField("Importe (€)", text: $form.amount, prompt: Text("1.250,00"))
                errorText(for: .amount)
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
        .frame(width: 420, height: 320)
        .onChange(of: form) {
            fieldErrors = [:]
            saveError = nil
        }
    }

    @ViewBuilder
    private func errorText(for field: NewCashDepositField) -> some View {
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
                } catch let error as CashDepositError {
                    fieldErrors = Self.fieldErrors(for: error)
                    saveError = fieldErrors.isEmpty ? Self.saveErrorMessage : nil
                } catch {
                    saveError = Self.saveErrorMessage
                }
                isSaving = false
            }
        }
    }

    private static let saveErrorMessage = "No se pudo guardar el ingreso. Inténtalo de nuevo."

    private static func fieldErrors(for error: CashDepositError) -> [NewCashDepositField: String] {
        switch error {
        case .amountMustBePositive:
            [.amount: "El importe debe ser mayor que cero."]
        }
    }
}
