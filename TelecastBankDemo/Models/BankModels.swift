import Foundation

struct DemoUser: Identifiable, Equatable {
    let id: UUID
    var fullName: String
    var email: String
    var password: String
    var phone: String
    var dateOfBirth: Date
    var accountType: AccountKind
}

enum AccountKind: String, CaseIterable, Identifiable {
    case checking = "Checking"
    case savings = "Savings"

    var id: String { rawValue }
}

struct BankAccount: Identifiable, Equatable {
    let id: UUID
    var name: String
    var maskedNumber: String
    var balance: Decimal
    var kind: AccountKind
}

enum TransactionKind: String, CaseIterable, Identifiable {
    case deposit = "Deposit"
    case withdrawal = "Withdrawal"
    case transfer = "Transfer"
    case billPayment = "Bill Payment"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .deposit: return "arrow.down.circle.fill"
        case .withdrawal: return "arrow.up.circle.fill"
        case .transfer: return "arrow.left.arrow.right.circle.fill"
        case .billPayment: return "doc.text.fill"
        }
    }
}

struct BankTransaction: Identifiable, Equatable {
    let id: UUID
    var title: String
    var subtitle: String
    var amount: Decimal
    var date: Date
    var kind: TransactionKind
    var isCredit: Bool
    var isFlagged: Bool = false
}

struct Payee: Identifiable, Hashable {
    let id: UUID
    var name: String
    var detail: String
}

enum MoneyOperation: String, CaseIterable, Identifiable {
    case transfer = "Transfer"
    case deposit = "Deposit"
    case withdraw = "Withdraw"
    case payBill = "Pay bill"

    var id: String { rawValue }
}
