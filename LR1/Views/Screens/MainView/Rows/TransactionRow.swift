struct TransactionRow<T: Accountable & ObservableObject>: View {
    @ObservedObject var transaction: Transaction
    @ObservedObject var account: T
    
    private var isOut: Bool {
        if let account = account as? Account { return transaction.fromAccount?.number == account.number }
        if let deposit = account as? Deposit { return transaction.fromDeposit?.number == deposit.number }
        return false
    }
    
    private var number: String {
        let targetNumber: String?
            let isOpen: Bool?

            if isOut {
                targetNumber = transaction.toAccount?.number ?? transaction.toDeposit?.number
                isOpen = transaction.toAccount?.isOpen ?? transaction.toDeposit?.isOpen
            } else {
                targetNumber = transaction.fromAccount?.number ?? transaction.fromDeposit?.number
                isOpen = transaction.fromAccount?.isOpen ?? transaction.fromDeposit?.isOpen
            }

            var result = targetNumber ?? "Неизвестный"
            
            if let open = isOpen, !open {
                result += " (Закрыт)"
            }

            return result
    }
    
    var body: some View {
        VStack {
            HStack {
                VStack(alignment: .leading ,spacing: 5) {
                    Text("\(transaction.swiftAmount.description)    \(isOut ? "Расход" : "Пополнение")    \(transaction.category?.description ?? "Неизвесная")")
                    Text("\(isOut ? "Получатель: " : "Отправитель: ")  \(number)")
                    Text("\(transaction.date?.formatted(.dateTime) ?? "Неизвестная")")
                        .font(.system(size: 14, weight: .bold))
                }
            }
            .padding()
        }
        .listStyle()
    }
}
