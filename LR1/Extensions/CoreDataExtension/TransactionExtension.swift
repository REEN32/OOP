extension Transaction {
    var swiftAmount: Decimal {
        (amount as? Decimal ?? 0).round()
    }
}
