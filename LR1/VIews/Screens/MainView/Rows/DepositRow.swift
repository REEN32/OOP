struct DepositRow: View {
    @ObservedObject var deposit: Deposit
    
    var onClickManageDeposit: () -> Void
    
    var body: some View {
        VStack {
            HStack {
                VStack(alignment: .leading ,spacing: 3) {
                    Text("\(deposit.number ?? "ErrorDepositNumber")")
                    Text("Баланс: \(deposit.swiftBalance.round().description)")
                        .font(.system(size: 12, weight: .medium))
                    Text("Процентная ствка: \(deposit.interestRate ?? -1.0) %")
                        .font(.system(size: 10, weight: .regular))
                    Text("Дата окончания: \(deposit.endDate?.formatted(.dateTime.day().month().year()) ?? "ErrorDate")")
                        .font(.system(size: 10, weight: .regular))
                }
                
                Spacer()
                
                VStack {
                    Button {
                        onClickManageDeposit()
                    } label: {
                        Text("Управление вкладом")
                    }
                }
            }
            .padding()
        }
        .listStyle()
    }
}
