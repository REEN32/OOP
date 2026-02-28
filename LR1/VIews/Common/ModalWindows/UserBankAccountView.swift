struct UserBankAccountView: View {
    @ObservedObject var user: User
    @ObservedObject var bank: Bank
    
    @StateObject var viewModel: MainViewModel
    
    @State private var bankScreen: UserBankScreens = .account
    
    var body: some View {
        ZStack {
            VStack {
                HStack {
                    Button {
                        viewModel.menuScreen = .bankList(user)
                    } label: {
                        Text("Назад")
                    }
                    Spacer()
                    Spacer()
                    Text(bank.name ?? "ErrorBankName")
                        .titleStyle()
                    Spacer()
                    Spacer()
                    Spacer()
                }
                HStack(spacing: 30) {
                    Button {
                        bankScreen = .account
                    } label: {
                        Text("Счета")
                            .padding(6)
                            .frame(maxWidth: .infinity)
                    }
                    .bankButtonStyle(isSelected: bankScreen == .account)
                    Button {
                        bankScreen = .deposit
                    } label: {
                        Text("Вклады")
                            .padding(6)
                            .frame(maxWidth: .infinity)
                    }
                    .bankButtonStyle(isSelected: bankScreen == .deposit)
                }
                VStack {
                    switch bankScreen {
                    case .none:
                        EmptyView()
                    case .account:
                        accountList()
                    case .deposit:
                        depositList()
                    case .accountHistory(let account):
                        history(for: account)
                    case .depositHistory(let deposit):
                        history(for: deposit)
                    }
                }
            }
            .frame(maxHeight: .infinity, alignment: .topLeading)
            .padding()
        }
        .background(.thinMaterial)
        .clipShape(.rect(cornerRadius: 20))
        .padding(20)
    }
    
    @ViewBuilder
    private func accountList() -> some View {
        ScrollView {
            let accounts = bank.accounts(for: user)
            ForEach(accounts, id:\.self) { account in
                AccoutRow(account: account,
                          onClickManageAccount: { },
                          onClickAccoutHistory: {
                            bankScreen = .accountHistory(account)
                        })
            }
        }
    }
    
    @ViewBuilder
    private func depositList() -> some View {
        ScrollView {
            let deposits = bank.deposits(for: user)
            ForEach(deposits, id:\.self) { deposit in
                DepositRow(deposit: deposit, onClickManageDeposit: { },
                           onClickDepositHistory: {
                                bankScreen = .depositHistory(deposit)
                            })
            }
            
        }
    }
    
    @ViewBuilder
    private func history(for anyAccount: Accountable) -> some View {
        ScrollView {
            if let account = anyAccount as? Account {
                ForEach(account.allTransactions, id: \.self) { transaction in
                    TransactionRow(transaction: transaction, account: account)
                }
            } else if let deposit = anyAccount as? Deposit {
                ForEach(deposit.allTransactions, id: \.self) { transaction in
                    TransactionRow(transaction: transaction, account: deposit)
                }
            }
        }
    }
}
