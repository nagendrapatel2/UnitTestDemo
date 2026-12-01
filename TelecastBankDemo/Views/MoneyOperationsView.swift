import SwiftUI

struct MoneyOperationsView: View {
    @EnvironmentObject private var store: BankStore
    @State private var operation: MoneyOperation = .transfer
    @State private var sourceAccountID: UUID?
    @State private var destinationAccountID: UUID?
    @State private var payeeID: UUID?
    @State private var amount = ""
    @State private var note = ""
    @State private var scheduledDate = Date()
    @State private var instantTransfer = true
    @State private var recurring = false
    @State private var occurrences = 2
    @State private var showReview = false
    @State private var showError = false
    @State private var errorMessage = ""
    @FocusState private var amountFocused: Bool

    var body: some View {
        Form {
            Section("Operation") {
                Picker("Operation", selection: $operation) {
                    ForEach(MoneyOperation.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.menu)
                .accessibilityIdentifier("money.operationPicker")
            }

            Section("Details") {
                Picker("From", selection: sourceBinding) {
                    ForEach(store.accounts) { account in
                        Text("\(account.name) — \(account.balance.currencyText)").tag(account.id)
                    }
                }
                .accessibilityIdentifier("money.sourceAccountPicker")

                if operation == .transfer {
                    Picker("To", selection: destinationBinding) {
                        ForEach(store.accounts) { account in
                            Text(account.name).tag(account.id)
                        }
                    }
                    .accessibilityIdentifier("money.destinationAccountPicker")
                }

                if operation == .payBill {
                    Picker("Payee", selection: payeeBinding) {
                        ForEach(store.payees) { payee in
                            Text(payee.name).tag(payee.id)
                        }
                    }
                    .accessibilityIdentifier("money.payeePicker")
                }

                TextField("Amount", text: $amount)
                    .keyboardType(.decimalPad)
                    .focused($amountFocused)
                    .accessibilityIdentifier("money.amountField")

                TextField(operation == .payBill ? "Memo (optional)" : "Note (optional)", text: $note, axis: .vertical)
                    .lineLimit(2...4)
                    .accessibilityIdentifier("money.noteField")
            }

            if operation == .transfer || operation == .payBill {
                Section("Schedule") {
                    DatePicker("Date", selection: $scheduledDate, in: Date()..., displayedComponents: .date)
                        .accessibilityIdentifier("money.scheduleDatePicker")
                    Toggle("Process instantly", isOn: $instantTransfer)
                        .accessibilityIdentifier("money.instantToggle")
                    Toggle("Repeat payment", isOn: $recurring)
                        .accessibilityIdentifier("money.recurringToggle")
                    if recurring {
                        Stepper("Occurrences: \(occurrences)", value: $occurrences, in: 2...12)
                            .accessibilityIdentifier("money.occurrencesStepper")
                    }
                }
            }

            Section {
                Button("Review \(operation.rawValue.lowercased())") {
                    amountFocused = false
                    validateAndReview()
                }
                .frame(maxWidth: .infinity)
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("money.reviewButton")
            } footer: {
                Text("Demo actions update in-memory balances and activity immediately.")
            }
        }
        .navigationTitle("Move money")
        .onAppear { setDefaultsIfNeeded() }
        .onChange(of: operation) { _, _ in resetForm(keepOperation: true) }
        .confirmationDialog("Confirm \(operation.rawValue.lowercased())", isPresented: $showReview, titleVisibility: .visible) {
            Button("Confirm \(amount.decimalAmount?.currencyText ?? "")") { execute() }
                .accessibilityIdentifier("money.confirmButton")
            Button("Cancel", role: .cancel) { }
        } message: {
            Text(note.isEmpty ? "No note supplied" : note)
        }
        .alert("Cannot complete operation", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
        .overlay(alignment: .bottom) {
            if let toast = store.toastMessage {
                Text(toast)
                    .font(.callout.weight(.semibold))
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .background(.green, in: Capsule())
                    .foregroundStyle(.white)
                    .padding(.bottom, 12)
                    .accessibilityIdentifier("money.successToast")
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
    }

    private var sourceBinding: Binding<UUID> {
        Binding(get: { sourceAccountID ?? store.accounts.first?.id ?? UUID() }, set: { sourceAccountID = $0 })
    }
    private var destinationBinding: Binding<UUID> {
        Binding(get: { destinationAccountID ?? store.accounts.dropFirst().first?.id ?? store.accounts.first?.id ?? UUID() }, set: { destinationAccountID = $0 })
    }
    private var payeeBinding: Binding<UUID> {
        Binding(get: { payeeID ?? store.payees.first?.id ?? UUID() }, set: { payeeID = $0 })
    }

    private func setDefaultsIfNeeded() {
        sourceAccountID = sourceAccountID ?? store.accounts.first?.id
        destinationAccountID = destinationAccountID ?? store.accounts.dropFirst().first?.id
        payeeID = payeeID ?? store.payees.first?.id
    }

    private func validateAndReview() {
        guard let value = amount.decimalAmount, value > 0 else {
            errorMessage = "Enter a valid amount greater than zero."
            showError = true
            return
        }
        if operation == .transfer && sourceBinding.wrappedValue == destinationBinding.wrappedValue {
            errorMessage = "Choose two different accounts."
            showError = true
            return
        }
        showReview = true
    }

    private func execute() {
        guard let value = amount.decimalAmount else { return }
        let source = sourceBinding.wrappedValue
        let result: String?
        switch operation {
        case .deposit:
            result = store.deposit(accountID: source, amount: value, note: note)
        case .withdraw:
            result = store.withdraw(accountID: source, amount: value, note: note)
        case .transfer:
            result = store.transfer(from: source, to: destinationBinding.wrappedValue, amount: value, note: note)
        case .payBill:
            result = store.payBill(accountID: source, payeeID: payeeBinding.wrappedValue, amount: value, memo: note)
        }
        if let result {
            errorMessage = result
            showError = true
        } else {
            amount = ""
            note = ""
            Task {
                try? await Task.sleep(for: .seconds(2))
                store.toastMessage = nil
            }
        }
    }

    private func resetForm(keepOperation: Bool) {
        amount = ""
        note = ""
        scheduledDate = Date()
        instantTransfer = true
        recurring = false
        occurrences = 2
        setDefaultsIfNeeded()
    }
}

private extension String {
    var decimalAmount: Decimal? {
        Decimal(string: replacingOccurrences(of: ",", with: ""), locale: Locale(identifier: "en_US_POSIX"))
    }
}

extension Decimal {
    var currencyText: String {
        formatted(.currency(code: "USD").precision(.fractionLength(2)))
    }
}
