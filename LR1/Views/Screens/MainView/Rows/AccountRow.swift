struct AccoutRow: View {
    @ObservedObject var account: Account
    let currentUser: User? = UserManager.shared.currentUser
    
    var onClickManageAccount: () -> Void
    var onClickAccoutHistory: () -> Void
    
    var body: some View {
        VStack {
            HStack {
                VStack(alignment: .leading ,spacing: 5) {
                    Text("\(account.number ?? "ErrorAccountNumber")")
                    Text("Баланс: \(account.balance ?? -1.0)")
                        .font(.system(size: 14, weight: .bold))
                    Text(account.isBlocked ? "Заблокирован" : "Доступен")
                }
                
                Spacer()
                
                VStack {
                    if let user = currentUser, user.role == UserRole.manager.rawValue {
                        Button {
                            onClickAccoutHistory()
                        } label: {
                            Text("История счёта")
                                .frame(maxWidth: 130)
                        }
                        Button(role: .destructive) {
                            BankManager.shared.blockUnblockAccout(account)
                        } label: {
                            Text(account.isBlocked ? "Разблокировать счёт" : "Заблокировать счёт")
                                .foregroundStyle(.red)
                                .frame(maxWidth: 130)
                        }
                    } else {
                        Button {
                            onClickManageAccount()
                        } label: {
                            Text("Управление счётом")
                        }
                    }
                }
            }
            .padding()
        }
        .listStyle()
    }
}
