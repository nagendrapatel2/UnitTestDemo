import SwiftUI
import UIKit

struct ActivityView: View {
    @EnvironmentObject private var store: BankStore
    @State private var query = ""
    @State private var filter: TransactionKind?
    @State private var selectedTransaction: BankTransaction?

    private var filteredTransactions: [BankTransaction] {
        store.transactions.filter { transaction in
            let matchesText = query.isEmpty || transaction.title.localizedCaseInsensitiveContains(query) || transaction.subtitle.localizedCaseInsensitiveContains(query)
            let matchesKind = filter == nil || transaction.kind == filter
            return matchesText && matchesKind
        }
    }

    var body: some View {
        List {
            if filteredTransactions.isEmpty {
                ContentUnavailableView.search(text: query)
                    .accessibilityIdentifier("activity.emptyState")
            } else {
                ForEach(filteredTransactions) { transaction in
                    Button { selectedTransaction = transaction } label: {
                        TransactionRow(transaction: transaction)
                    }
                    .buttonStyle(.plain)
                    .swipeActions(edge: .trailing) {
                        Button(transaction.isFlagged ? "Unflag" : "Flag") {
                            store.toggleFlag(transactionID: transaction.id)
                        }
                        .tint(.orange)
                    }
                    .contextMenu {
                        Button(transaction.isFlagged ? "Remove flag" : "Flag transaction") {
                            store.toggleFlag(transactionID: transaction.id)
                        }
                        Button("Copy reference") { UIPasteboard.general.string = transaction.id.uuidString }
                    }
                }
            }
        }
        .navigationTitle("Activity")
        .searchable(text: $query, prompt: "Search transactions")
        .accessibilityIdentifier("activity.transactionList")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button("All activity") { filter = nil }
                    Divider()
                    ForEach(TransactionKind.allCases) { kind in
                        Button(kind.rawValue) { filter = kind }
                    }
                } label: {
                    Label(filter?.rawValue ?? "Filter", systemImage: "line.3.horizontal.decrease.circle")
                }
                .accessibilityIdentifier("activity.filterMenu")
            }
        }
        .sheet(item: $selectedTransaction) { transaction in
            TransactionDetailView(transaction: transaction)
        }
    }
}

struct TransactionDetailView: View {
    @Environment(\.dismiss) private var dismiss
    let transaction: BankTransaction

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Spacer()
                        VStack(spacing: 12) {
                            Image(systemName: transaction.kind.symbol)
                                .font(.system(size: 48))
                                .foregroundStyle(transaction.isCredit ? .green : .blue)
                            Text((transaction.isCredit ? "+" : "−") + transaction.amount.currencyText)
                                .font(.title.bold())
                        }
                        Spacer()
                    }
                }
                Section("Details") {
                    LabeledContent("Merchant", value: transaction.title)
                    LabeledContent("Description", value: transaction.subtitle)
                    LabeledContent("Type", value: transaction.kind.rawValue)
                    LabeledContent("Date", value: transaction.date.formatted(date: .long, time: .shortened))
                    LabeledContent("Status", value: "Completed")
                }
                Section {
                    ShareLink(item: "Transaction: \(transaction.title), \(transaction.amount.currencyText)") {
                        Label("Share receipt", systemImage: "square.and.arrow.up")
                    }
                    .accessibilityIdentifier("transactionDetail.shareButton")
                }
            }
            .navigationTitle("Transaction")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .accessibilityIdentifier("transactionDetail.doneButton")
                }
            }
        }
    }
}
