struct BankRow: View {
    @ObservedObject var bank: Bank
    
    var body: some View {
        VStack {
            HStack {
                VStack(alignment: .leading ,spacing: 5) {
                    Text("\(bank.name ?? "ErrorBankName")")
                }
                
                Spacer()
                
                VStack {
                    if UserManager.shared.currentUser?.role == UserRole.admin.rawValue {
                        Button(role: .destructive) {
                            BankManager.shared.deleteBank(bank)
                        } label: {
                            Text("Удалить банк")
                                .foregroundStyle(Color(.systemRed))
                        }
                    }
                }
                
                
            }
            .padding()
        }
        .listStyle()
    }
}
