struct AccoutRow: View {
    @ObservedObject var account: Account
    
    var onClickManageAccount: () -> Void
    
    var body: some View {
        VStack {
            HStack {
                VStack(alignment: .leading ,spacing: 5) {
                    Text("\(account.number ?? "ErrorAccountNumber")")
                    Text("Баланс: \(account.balance ?? -1.0)")
                        .font(.system(size: 14, weight: .bold))
                }
                
                Spacer()
                
                VStack {
                    Button {
                        onClickManageAccount()
                    } label: {
                        Text("Управление счётом")
                    }
                }
            }
            .padding()
        }
        .listStyle()
    }
}
