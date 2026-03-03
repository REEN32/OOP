struct PersonalBankAccauntWindow: View {
    @ObservedObject var bank: Bank
    let user: User? = UserManager.shared.currentUser
    
    @StateObject private var bankViewModel: BankViewModel = BankViewModel()
    @StateObject var viewModel: MainViewModel = MainViewModel()
    
    @State private var bankScreen: BankScreens = .account
    @State private var monthCount: Int = 0
    @State private var percent: Decimal = 0.0
    @State private var showSelectDepositAlert: Bool = false
    
    var body: some View {
        ZStack {
            VStack {
                Text(bank.name ?? "ErrorBankName")
                    .titleStyle()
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
        VStack {
            HStack {
                Spacer()
                Button {
                    bankViewModel.openAccount(for: user, in: bank)
                } label: {
                    Text("Открыть новый счёт")
                }
                Spacer()
            }
            ScrollView {
                if let user = user {
                    let accounts = bank.accounts(for: user)
                    ForEach(accounts, id:\.self) { account in
                        AccoutRow(account: account,
                                  onClickManageAccount: {
                            viewModel.menuScreen = .accountManagement(account)
                        }, onClickAccoutHistory: { })
                    }
                }
            }
        }
    }
    
    @ViewBuilder
    private func depositList() -> some View {
        VStack {
            HStack {
                Spacer()
                Button {
                    showSelectDepositAlert = true
                    if !showSelectDepositAlert && monthCount != 0 && percent != 0.0 {
                        bankViewModel.openDeposit(for: user, in: bank, month: monthCount, percent: percent)
                    }
                } label: {
                    Text("Открыть новый вклад")
                }
                Spacer()
            }
            ScrollView {
                if let user = user {
                    let deposits = bank.deposits(for: user)
                    ForEach(deposits, id:\.self) { deposit in
                        DepositRow(deposit: deposit, onClickManageDeposit: {
                            viewModel.menuScreen = .depositManagement(deposit)
                        }, onClickDepositHistory: {})
                    }
                }
            }
        }
        .sheet(isPresented: $showSelectDepositAlert) {
            ZStack {
                LinearGradient(colors: [.cyan.opacity(0.8), .blue.opacity(0.8)], startPoint: .top, endPoint: .bottom)
                VStack {
                    Text("Выберите условия депозита")
                        .font(.system(size: 18, weight: .bold))
                        .padding()
                    VStack(alignment: .center, spacing: 10) {
                        depositButtoon(month: 6, percent: 5)
                        depositButtoon(month: 13, percent: 12.5)
                        depositButtoon(month: 26, percent: 13.9)
                        depositButtoon(month: 60, percent: 15.8)
                        Button(role: .cancel) {
                            showSelectDepositAlert = false
                        } label: {
                            Text("Отмена")
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(30)
            }
            .frame(maxWidth: .infinity)
        }
    }
    
    @ViewBuilder
    private func depositButtoon(month: Int, percent: Decimal) -> some View {
        Button {
            bankViewModel.openDeposit(for: user, in: bank, month: month, percent: percent)
            showSelectDepositAlert = false
        } label: {
            Text("\(percent.description) %, \(month) месяцев")
                .frame(maxWidth: 200)
        }
    }
}

