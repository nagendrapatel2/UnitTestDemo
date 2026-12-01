import Foundation
import SwiftUI

@MainActor
final class BankStore: ObservableObject {
    @Published var currentUser: DemoUser?
    @Published var accounts: [BankAccount]
    @Published var transactions: [BankTransaction]
    @Published var payees: [Payee]
    @Published var toastMessage: String?

    @Published var notificationsEnabled = true
    @Published var biometricLoginEnabled = false
    @Published var appearance = "System"
    @Published var sessionTimeout = 5
    @Published var spendingLimit = 750.0

    private var users: [DemoUser]

    init() {
        let calendar = Calendar(identifier: .gregorian)
        let demoUser = DemoUser(
            id: UUID(uuidString: "10000000-0000-0000-0000-000000000001")!,
            fullName: "Taylor Learner",
            email: "learner@telecastbank.demo",
            password: "Banking123!",
            phone: "+1 555 010 2026",
            dateOfBirth: calendar.date(from: DateComponents(year: 1994, month: 6, day: 15))!,
            accountType: .checking
        )
        users = [demoUser]
        accounts = [
            BankAccount(id: UUID(uuidString: "20000000-0000-0000-0000-000000000001")!, name: "Everyday Checking", maskedNumber: "•••• 1642", balance: 4_825.75, kind: .checking),
            BankAccount(id: UUID(uuidString: "20000000-0000-0000-0000-000000000002")!, name: "Rainy Day Savings", maskedNumber: "•••• 9084", balance: 12_450.00, kind: .savings)
        ]
        payees = [
            Payee(id: UUID(uuidString: "30000000-0000-0000-0000-000000000001")!, name: "Alex Morgan", detail: "Telecast Bank •••• 7120"),
            Payee(id: UUID(uuidString: "30000000-0000-0000-0000-000000000002")!, name: "City Power", detail: "Utility account •••• 4408"),
            Payee(id: UUID(uuidString: "30000000-0000-0000-0000-000000000003")!, name: "Northside Internet", detail: "Broadband account •••• 1935")
        ]
        transactions = Self.seedTransactions()
    }

    var isAuthenticated: Bool { currentUser != nil }
    var totalBalance: Decimal { accounts.reduce(0) { $0 + $1.balance } }

    func login(email: String, password: String) -> Bool {
        guard let user = users.first(where: {
            $0.email.localizedCaseInsensitiveCompare(email.trimmingCharacters(in: .whitespacesAndNewlines)) == .orderedSame && $0.password == password
        }) else {
            return false
        }
        currentUser = user
        return true
    }

    func register(fullName: String, email: String, password: String, phone: String, dateOfBirth: Date, accountType: AccountKind) -> String? {
        let cleanName = fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard cleanName.count >= 2 else { return "Enter your full name." }
        guard cleanEmail.contains("@") && cleanEmail.contains(".") else { return "Enter a valid email address." }
        guard password.count >= 8 else { return "Password must contain at least 8 characters." }
        guard !users.contains(where: { $0.email.localizedCaseInsensitiveCompare(cleanEmail) == .orderedSame }) else { return "An account with this email already exists." }

        let user = DemoUser(id: UUID(), fullName: cleanName, email: cleanEmail, password: password, phone: phone, dateOfBirth: dateOfBirth, accountType: accountType)
        users.append(user)
        currentUser = user
        return nil
    }

    func logout() {
        currentUser = nil
        toastMessage = nil
    }

    func deposit(accountID: UUID, amount: Decimal, note: String) -> String? {
        guard amount > 0 else { return "Enter an amount greater than zero." }
        guard let index = accounts.firstIndex(where: { $0.id == accountID }) else { return "Account not found." }
        accounts[index].balance += amount
        addTransaction(title: note.isEmpty ? "Mobile check deposit" : note, subtitle: accounts[index].name, amount: amount, kind: .deposit, isCredit: true)
        toastMessage = "Deposit completed"
        return nil
    }

    func withdraw(accountID: UUID, amount: Decimal, note: String) -> String? {
        guard amount > 0 else { return "Enter an amount greater than zero." }
        guard let index = accounts.firstIndex(where: { $0.id == accountID }) else { return "Account not found." }
        guard accounts[index].balance >= amount else { return "Insufficient funds." }
        accounts[index].balance -= amount
        addTransaction(title: note.isEmpty ? "Cash withdrawal" : note, subtitle: accounts[index].name, amount: amount, kind: .withdrawal, isCredit: false)
        toastMessage = "Withdrawal completed"
        return nil
    }

    func transfer(from sourceID: UUID, to destinationID: UUID, amount: Decimal, note: String) -> String? {
        guard sourceID != destinationID else { return "Choose two different accounts." }
        guard amount > 0 else { return "Enter an amount greater than zero." }
        guard let sourceIndex = accounts.firstIndex(where: { $0.id == sourceID }),
              let destinationIndex = accounts.firstIndex(where: { $0.id == destinationID }) else { return "Account not found." }
        guard accounts[sourceIndex].balance >= amount else { return "Insufficient funds." }
        accounts[sourceIndex].balance -= amount
        accounts[destinationIndex].balance += amount
        addTransaction(title: note.isEmpty ? "Account transfer" : note, subtitle: "To \(accounts[destinationIndex].name)", amount: amount, kind: .transfer, isCredit: false)
        toastMessage = "Transfer completed"
        return nil
    }

    func payBill(accountID: UUID, payeeID: UUID, amount: Decimal, memo: String) -> String? {
        guard amount > 0 else { return "Enter an amount greater than zero." }
        guard let accountIndex = accounts.firstIndex(where: { $0.id == accountID }) else { return "Account not found." }
        guard let payee = payees.first(where: { $0.id == payeeID }) else { return "Payee not found." }
        guard accounts[accountIndex].balance >= amount else { return "Insufficient funds." }
        accounts[accountIndex].balance -= amount
        addTransaction(title: payee.name, subtitle: memo.isEmpty ? "Online bill payment" : memo, amount: amount, kind: .billPayment, isCredit: false)
        toastMessage = "Bill payment completed"
        return nil
    }

    func toggleFlag(transactionID: UUID) {
        guard let index = transactions.firstIndex(where: { $0.id == transactionID }) else { return }
        transactions[index].isFlagged.toggle()
    }

    func updateProfile(name: String, phone: String) {
        guard var user = currentUser else { return }
        user.fullName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        user.phone = phone.trimmingCharacters(in: .whitespacesAndNewlines)
        currentUser = user
        if let index = users.firstIndex(where: { $0.id == user.id }) { users[index] = user }
        toastMessage = "Profile updated"
    }

    private func addTransaction(title: String, subtitle: String, amount: Decimal, kind: TransactionKind, isCredit: Bool) {
        transactions.insert(BankTransaction(id: UUID(), title: title, subtitle: subtitle, amount: amount, date: Date(), kind: kind, isCredit: isCredit), at: 0)
    }

    private static func seedTransactions() -> [BankTransaction] {
        let calendar = Calendar.current
        func daysAgo(_ days: Int) -> Date { calendar.date(byAdding: .day, value: -days, to: Date()) ?? Date() }
        return [
            BankTransaction(id: UUID(uuidString: "40000000-0000-0000-0000-000000000001")!, title: "Payroll deposit", subtitle: "Telecast Learning Inc.", amount: 2_850.00, date: daysAgo(1), kind: .deposit, isCredit: true),
            BankTransaction(id: UUID(uuidString: "40000000-0000-0000-0000-000000000002")!, title: "City Power", subtitle: "Automatic payment", amount: 126.42, date: daysAgo(2), kind: .billPayment, isCredit: false),
            BankTransaction(id: UUID(uuidString: "40000000-0000-0000-0000-000000000003")!, title: "Corner Market", subtitle: "Debit card purchase", amount: 64.18, date: daysAgo(3), kind: .withdrawal, isCredit: false),
            BankTransaction(id: UUID(uuidString: "40000000-0000-0000-0000-000000000004")!, title: "Savings transfer", subtitle: "To Rainy Day Savings", amount: 300.00, date: daysAgo(5), kind: .transfer, isCredit: false),
            BankTransaction(id: UUID(uuidString: "40000000-0000-0000-0000-000000000005")!, title: "Coffee House", subtitle: "Mobile wallet", amount: 8.75, date: daysAgo(6), kind: .withdrawal, isCredit: false),
            BankTransaction(id: UUID(uuidString: "40000000-0000-0000-0000-000000000006")!, title: "Tax refund", subtitle: "Government deposit", amount: 540.00, date: daysAgo(9), kind: .deposit, isCredit: true)
        ]
    }
}
