struct MainView: View {
    @FetchRequest(sortDescriptors:
                    [NSSortDescriptor(keyPath: \User.role, ascending: true),
                     NSSortDescriptor(keyPath: \User.firstName, ascending: true)])
    private var users: FetchedResults<User>
    
    @FetchRequest(sortDescriptors:
                    [NSSortDescriptor(keyPath: \Bank.name, ascending: true)])
    private var banks: FetchedResults<Bank>
    
    @StateObject private var viewModel = MainViewModel()
    @StateObject private var bankViewModel = BankViewModel()
    
    @Binding var appState: AppState
    
    var body: some View {
        ZStack {
            LinearGradient(colors: [.cyan, .blue], startPoint: .top, endPoint: .bottom)
            GeometryReader { proxy in
                HStack {
                    VStack(alignment: .leading, spacing: 0) {
                        headerSection
                        
                        Divider()
                            .padding(.horizontal)
                        
                        VStack {
                            menuButtons(for: viewModel.actualyUser?.role ?? 0)
                        }
                        .padding()
                        .frame(maxWidth: .infinity,
                               maxHeight: .infinity,
                               alignment: .topLeading)
                    }
                    .sideMenu(proxy: proxy)
                    VStack {
                        switch viewModel.menuScreen {
                        case .none:
                            EmptyView()
                        case .userList:
                            userListView()
                        case .bankList(let user):
                            bankListView(user: user)
                        case .addBack:
                            AddBankWindow(onComplete: {
                                if let actualyUser = viewModel.actualyUser {
                                    viewModel.menuScreen = .bankList(actualyUser)
                                }
                            })
                        case .personalAccount:
                            if let bank = viewModel.selectedBank {
                                PersonalBankAccauntWindow(bank: bank, viewModel: viewModel)
                            }
                        case .accountManagement(let account):
                            AccountManagment(account: account, bankViewModel: bankViewModel, onClickCloseAccount: {
                                bankViewModel.confirmDeleteAccount(account)
                            }, onClickBack: {
                                viewModel.menuScreen = .personalAccount
                            })
                        case .depositManagement(let deposit):
                            DepositManagment(deposit: deposit, bankViewModel: bankViewModel, onClickCloseAccount: {
                                bankViewModel.confirmDeleteDeposit(deposit)
                            }, onClickBack: {
                                viewModel.menuScreen = .personalAccount
                            })
                        case .userAccount(let user):
                            if let bank = viewModel.selectedBank {
                                UserBankAccountView(user: user, bank: bank, viewModel: viewModel)
                            }
                        }
                    }
                }
            }
        }
        .confirmationDialog(bankViewModel.isDeletedAccount ? "Вы точно хотите удалить счёт?" : "Вы точно хотите удалить вклад?", isPresented: $bankViewModel.showAlert, titleVisibility: .visible) {
            Button(role: .destructive) {
                bankViewModel.isDeletedAccount ? bankViewModel.deleteAccount() : bankViewModel.deleteDeposit()
                if !bankViewModel.showErrorAlert {
                    viewModel.menuScreen = .personalAccount
                }
            } label: {
                Text("Да")
                    .foregroundStyle(Color(.systemRed))
            }
            Button(role: .cancel) {
                
            } label: {
                Text("Отменить")
            }
        }
        .alert("Ошибка", isPresented: $bankViewModel.showErrorAlert) {
            Button("OK") {}
        } message: {
            Text(bankViewModel.errorMessage)
        }
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading) {
            HStack {
                Text("\(viewModel.actualyUser?.firstName ?? "German") \(viewModel.actualyUser?.lastName ?? "Miller")")
                    .font(.system(size: 16,
                                  weight: .bold))
                Spacer()
                Button(role: .destructive) {
                    appState = .login
                } label: {
                    Text("Выйти")
                        .foregroundStyle(.red)
                }
                .buttonStyle(.plain)
            }
            Text("(\(viewModel.actualyUser?.rolName ?? "No Role"))")
                .font(.system(size: 10,
                              weight: .regular))
        }
        .padding()
    }
    
    @ViewBuilder
    private func userListView() -> some View {
        ScrollView {
            VStack {
                ForEach(users, id:\.self) { user in
                    if viewModel.actualyUser?.role == UserRole.admin.rawValue {
                        UserRow(user: user, actualyUserRole: viewModel.actualyUser?.role ?? 1) {
                            viewModel.deleteTapped(user)
                        } onChangeAccess: {
                            viewModel.changeAccessTapped(user)
                        } onChangeRole: { newRole in
                            viewModel.changeRoleTapped(user, role: newRole)
                        } onShowAccounts: {
                            viewModel.menuScreen = .bankList(user)
                        }
                    } else if (viewModel.actualyUser?.role ?? UserRole.client.rawValue) < user.role {
                        UserRow(user: user, actualyUserRole: viewModel.actualyUser?.role ?? 1) {
                            viewModel.deleteTapped(user)
                        } onChangeAccess: {
                            viewModel.changeAccessTapped(user)
                        } onChangeRole: { newRole in
                            viewModel.changeRoleTapped(user, role: newRole)
                        } onShowAccounts: {
                            viewModel.menuScreen = .bankList(user)
                        }
                    }
                }
            }
            .padding()
        }
        .alert("Ошибка", isPresented: $viewModel.showErrorAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.errorMessage)
        }
    }
    
    @ViewBuilder
    private func menuButtons(for role: Int32) -> some View {
        let userRole = UserRole(rawValue: role) ?? .client
        
        switch userRole {
        case UserRole.admin, UserRole.manager:
            Button {
                viewModel.menuScreen = .userList
            } label: {
                Text("Список пользователей")
                    .font(.system(size: 10))
                    .frame(maxWidth: .infinity)
            }
            
            if userRole == UserRole.admin {
                Button {
                    if let actualyUser = viewModel.actualyUser {
                        viewModel.menuScreen = .bankList(actualyUser)
                    }
                } label: {
                    Text("Банки")
                        .font(.system(size: 10))
                        .frame(maxWidth: .infinity)
                }
            }
            
            if userRole == UserRole.manager {
                
            }
            
        case UserRole.client:
            Button {
                if let actualyUser = viewModel.actualyUser {
                    viewModel.menuScreen = .bankList(actualyUser)
                }
            } label: {
                Text("Банки")
                    .font(.system(size: 10))
                    .frame(maxWidth: .infinity)
            }
        }
    }
    
    @ViewBuilder
    private func bankListView(user: User) -> some View {
        ScrollView {
            VStack {
                if UserManager.shared.currentUser?.role == UserRole.admin.rawValue {
                    Button {
                        viewModel.menuScreen = .addBack
                    } label: {
                        Text("Добавить новый банк")
                    }
                    .frame(maxWidth: .infinity)
                }
                ForEach(banks, id:\.self) { bank in
                    BankRow(bank: bank,
                            userRole: viewModel.actualyUser?.role ?? UserRole.client.rawValue,
                            onClickPersonalAccount: {
                                viewModel.selectedBank = bank
                                viewModel.menuScreen = .personalAccount
                            },
                            onViewAccounts: {
                                viewModel.selectedBank = bank
                                viewModel.menuScreen = .userAccount(user)
                            }
                    )
                }
            }
            .padding()
        }
    }
    
}

#Preview {
    MainView(appState: .constant(.main))
}
