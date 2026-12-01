import SwiftUI

struct DashboardView: View {
    @EnvironmentObject private var store: BankStore
    @State private var showBalance = true
    @State private var selectedAccount: BankAccount?
    @State private var showNotifications = false

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Total balance")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    HStack {
                        Text(showBalance ? store.totalBalance.currencyText : "$••••••")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .accessibilityIdentifier("dashboard.totalBalance")
                        Spacer()
                        Button {
                            showBalance.toggle()
                        } label: {
                            Image(systemName: showBalance ? "eye.slash" : "eye")
                        }
                        .accessibilityLabel(showBalance ? "Hide balance" : "Show balance")
                        .accessibilityIdentifier("dashboard.balanceVisibilityButton")
                    }
                }
                .padding(.vertical, 8)
            }

            Section("Accounts") {
                ForEach(store.accounts) { account in
                    Button {
                        selectedAccount = account
                    } label: {
                        HStack(spacing: 14) {
                            Image(systemName: account.kind == .checking ? "creditcard.fill" : "banknote.fill")
                                .font(.title2)
                                .foregroundStyle(.blue)
                            VStack(alignment: .leading) {
                                Text(account.name).font(.headline)
                                Text(account.maskedNumber).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(showBalance ? account.balance.currencyText : "$••••")
                                .fontWeight(.semibold)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("dashboard.account.\(account.kind.rawValue.lowercased())")
                }
            }

            Section("Savings goal") {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Emergency fund")
                        Spacer()
                        Text("83%")
                            .foregroundStyle(.secondary)
                    }
                    ProgressView(value: 0.83)
                        .tint(.green)
                        .accessibilityIdentifier("dashboard.savingsProgress")
                    Gauge(value: 12_450, in: 0...15_000) {
                        Text("Savings goal")
                    } currentValueLabel: {
                        Text("$12,450")
                    }
                    .gaugeStyle(.accessoryLinearCapacity)
                    .accessibilityIdentifier("dashboard.savingsGauge")
                }
            }

            Section("Recent activity") {
                ForEach(store.transactions.prefix(3)) { transaction in
                    TransactionRow(transaction: transaction)
                }
            }
        }
        .navigationTitle("Hello, \(store.currentUser?.fullName.components(separatedBy: " ").first ?? "Learner")")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showNotifications = true } label: {
                    Image(systemName: "bell.badge")
                }
                .accessibilityLabel("Notifications")
                .accessibilityIdentifier("dashboard.notificationsButton")
            }
        }
        .alert("Notifications", isPresented: $showNotifications) {
            Button("Mark all read") { }
            Button("Close", role: .cancel) { }
        } message: {
            Text("You have 2 demo notifications.")
        }
        .sheet(item: $selectedAccount) { account in
            AccountDetailView(accountID: account.id)
        }
    }
}

struct AccountDetailView: View {
    @EnvironmentObject private var store: BankStore
    @Environment(\.dismiss) private var dismiss
    let accountID: UUID

    private var account: BankAccount? { store.accounts.first { $0.id == accountID } }

    var body: some View {
        NavigationStack {
            List {
                if let account {
                    Section("Account") {
                        LabeledContent("Type", value: account.kind.rawValue)
                        LabeledContent("Number", value: account.maskedNumber)
                        LabeledContent("Available", value: account.balance.currencyText)
                    }
                    Section("Latest transactions") {
                        ForEach(store.transactions.prefix(4)) { TransactionRow(transaction: $0) }
                    }
                }
            }
            .navigationTitle(account?.name ?? "Account")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .accessibilityIdentifier("accountDetail.doneButton")
                }
            }
        }
    }
}

struct TransactionRow: View {
    let transaction: BankTransaction

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: transaction.kind.symbol)
                .foregroundStyle(transaction.isCredit ? .green : .blue)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(transaction.title).font(.body.weight(.medium))
                Text(transaction.subtitle).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text((transaction.isCredit ? "+" : "−") + transaction.amount.currencyText)
                    .foregroundStyle(transaction.isCredit ? .green : .primary)
                Text(transaction.date, format: .dateTime.month(.abbreviated).day())
                    .font(.caption2).foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("transaction.\(transaction.id.uuidString)")
    }
}
