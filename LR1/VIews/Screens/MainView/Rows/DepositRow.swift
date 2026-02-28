struct DepositRow: View {
    @ObservedObject var deposit: Deposit
    let currentUser: User? = UserManager.shared.currentUser
    
    var onClickManageDeposit: () -> Void
    var onClickDepositHistory: () -> Void
    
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
                    Text(deposit.isBlocked ? "Заблокирован" : "Активен")
                        .font(.system(size: 10, weight: .regular))
                }
                
                Spacer()
                
                VStack {
                    if let user = currentUser, user.role == UserRole.manager.rawValue {
                        Button {
                            onClickDepositHistory()
                        } label: {
                            Text("История вклада")
                        }
                        Button(role: .destructive) {
                            BankManager.shared.blockUnblockAccout(deposit)
                        } label: {
                            Text(deposit.isBlocked ? "Разблокировать вклад" : "Заблокировать вклад")
                                .foregroundStyle(.red)
                        }
                    } else {
                        Button {
                            onClickManageDeposit()
                        } label: {
                            Text("Управление вкладом")
                        }
                    }
                }
            }
            .padding()
        }
        .listStyle()
    }
}
