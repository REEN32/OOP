extension Account: Accountable {
    var swiftBalance: Decimal {
        get { (balance ?? 0) as Decimal }
        set { balance = newValue as NSDecimalNumber }
    }
    
    var allTransactions: [Transaction] {
        let outSet = outgoingTransactions as? Set<Transaction> ?? []
        let inSet = incomingTransactions as? Set<Transaction> ?? []
        return Array(outSet.union(inSet)).sorted {
            $0.date ?? Date() > $1.date ?? Date()
        }
    }
    
    var isBlock: Bool {
        get { isBlocked }
        set { isBlocked = newValue }
    }
}
