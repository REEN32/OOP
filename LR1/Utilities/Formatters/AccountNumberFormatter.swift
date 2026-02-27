class AccountNumberFormatter {
    static func format(for accountNumber: String) -> String {
        guard accountNumber.count <= 28 else { return String(accountNumber.dropLast()) }
        let formatted = accountNumber.filter { "0123456789".contains($0) }
        return formatted
    }
}
