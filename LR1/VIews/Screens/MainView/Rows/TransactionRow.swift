struct TransactionRow<T: Accountable & ObservableObject>: View {
    @ObservedObject var transaction: Transaction
    @ObservedObject var account: T
    
    private var isOut: Bool {
        if let account = account as? Account { return transaction.fromAccount?.number == account.number }
        if let deposit = account as? Deposit { return transaction.fromDeposit?.number == deposit.number }
        return false
    }
    
    var body: some View {
        VStack {
            HStack {
                VStack(alignment: .leading ,spacing: 5) {
                    Text("\(transaction.swiftAmount.description)  \(isOut ? "Расход" : "Пополнение")  \(transaction.category?.description ?? "Неизвесная")")
                    Text("\(transaction.date?.formatted(.dateTime) ?? "Неизвестная")")
                        .font(.system(size: 14, weight: .bold))
                }
            }
            .padding()
        }
        .listStyle()
    }
}
