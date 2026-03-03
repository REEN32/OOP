struct BankRow: View {
    @ObservedObject var bank: Bank
    
    let userRole: Int32
    
    var onClickPersonalAccount: () -> Void
    var onViewAccounts: () -> Void
    
    var body: some View {
        VStack {
            HStack {
                VStack(alignment: .leading ,spacing: 5) {
                    Text("\(bank.name ?? "ErrorBankName")")
                }
                
                Spacer()
                
                VStack {
                    if userRole == UserRole.admin.rawValue {
                        Button(role: .destructive) {
                            BankManager.shared.deleteBank(bank)
                        } label: {
                            Text("Удалить банк")
                                .foregroundStyle(Color(.systemRed))
                        }
                    }
                    
                    if userRole == UserRole.client.rawValue {
                        Button {
                            onClickPersonalAccount()
                        } label: {
                            Text("Личный кабинет")
                        }
                    }
                    
                    if userRole == UserRole.manager.rawValue {
                        Button {
                            onViewAccounts()
                        } label: {
                            Text("Просмотреть счета")
                        }
                    }
                }
                
                
            }
            .padding()
        }
        .listStyle()
    }
}
