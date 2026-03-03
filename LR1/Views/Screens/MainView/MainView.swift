struct MainView: View {
    @FetchRequest(sortDescriptors:
                    [NSSortDescriptor(keyPath: \User.role, ascending: true),
                     NSSortDescriptor(keyPath: \User.firstName, ascending: true)])
    private var users: FetchedResults<User>
    
    @FetchRequest(sortDescriptors:
                    [NSSortDescriptor(keyPath: \Bank.name, ascending: true)])
    private var banks: FetchedResults<Bank>
    
    @FetchRequest(sortDescriptors:
                    [NSSortDescriptor(keyPath: \Company.name, ascending: true)])
    private var companies: FetchedResults<Company>
    
    @FetchRequest(sortDescriptors:
                    [NSSortDescriptor(keyPath: \ActionLog.date, ascending: false)])
    private var logs: FetchedResults<ActionLog>
    
    @StateObject private var viewModel = MainViewModel()
    @StateObject private var bankViewModel = BankViewModel()
    @StateObject private var companyViewModel = CompanyViewModel()
    
    @Binding var appState: AppState
    
    @State private var showSheet: Bool = false
    @State private var showNotificationSheet: Bool = false
    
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
                        case .companyList:
                            companyListView()
                        case .addBack:
                            AddBankWindow(onComplete: {
                                if let actualyUser = viewModel.actualyUser {
                                    viewModel.menuScreen = .bankList(actualyUser)
                                }
                            })
                        case .addCompany:
                            AddCompanyWindow(onComplete: {
                                viewModel.menuScreen = .companyList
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
                        case .companyUserList:
                            companyUserList(company: companyViewModel.selectedCompany)
                        case .slaryRequests(let user):
                            salaryRequestView(user: user)
                        case .logs:
                            logsView()
                        }
                    }
                }
            }
        }
        .onAppear {
            if viewModel.actualyUser?.newNotification == true {
                showNotificationSheet = true
            }
        }
        .sheet(isPresented: $showNotificationSheet) {
            ZStack {
                LinearGradient(colors: [.cyan.opacity(0.8), .blue.opacity(0.8)], startPoint: .top, endPoint: .bottom)
                VStack {
                    HStack {
                        Spacer()
                        Text("Полученная сумма: \((viewModel.actualyUser?.salary ?? 0) == -1 ? 0 : viewModel.actualyUser?.salary ?? 0)")
                        Spacer()
                    }
                    if let user = viewModel.actualyUser {
                        if user.salary != -1 {
                            ScrollView {
                                VStack(spacing: 12) {
                                    let accounts = Array(user.accounts as? Set<Account> ?? [])
                                        .filter { $0.isOpen == true }
                                    
                                    ForEach(accounts, id: \.objectID) { account in
                                        Button {
                                            bankViewModel.transferSalary(toNumber: account.number ?? "",
                                                                         salary: user.salary as? Decimal ?? 0)
                                            viewModel.actualyUser?.newNotification = false
                                            showNotificationSheet = false
                                            CoreDataManager.shared.save()
                                        } label: {
                                            AccountSelectionRow(account: account)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                .padding()
                            }
                        } else {
                            Text("Заявка была откланена")
                            Button("OK") {
                                viewModel.actualyUser?.newNotification = false
                                showNotificationSheet = false
                                CoreDataManager.shared.save()
                            }
                        }
                    }
                    
                }
                .padding()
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
            
            Button {
                viewModel.menuScreen = .companyList
            } label: {
                Text("Предприятия")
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
                Button {
                    viewModel.menuScreen = .logs
                } label: {
                    Text("Логи")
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
            
            Button {
                viewModel.menuScreen = .companyList
            } label: {
                Text("Предприятия")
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
    
    @ViewBuilder
    private func companyListView() -> some View {
        ScrollView {
            VStack {
                if UserManager.shared.currentUser?.role == UserRole.admin.rawValue {
                    Button {
                        viewModel.menuScreen = .addCompany
                    } label: {
                        Text("Добавить новую компанию")
                    }
                    .frame(maxWidth: .infinity)
                }
                if UserManager.shared.currentUser?.role == UserRole.client.rawValue {
                    ForEach(companies, id:\.self) { company in
                        if UserManager.shared.currentUser?.company == company {
                            CompanyRow(company: company,
                                       onClickClients: {},
                                       onClickRequest: {
                                companyViewModel.companyToSalary = company
                                companyViewModel.showAlert = true
                            })
                        }
                    }
                } else {
                    ForEach(companies, id:\.self) { company in
                        CompanyRow(company: company,
                                   onClickClients: {
                            viewModel.menuScreen = .companyUserList
                            companyViewModel.selectedCompany = company
                        }, onClickRequest: {} )
                    }
                }
            }
            .padding()
        }
        .sheet(isPresented: $companyViewModel.showAlert) {
            ZStack {
                LinearGradient(colors: [.cyan.opacity(0.8), .blue.opacity(0.8)], startPoint: .top, endPoint: .bottom)
                VStack {
                    TextField("Введите зарплату", text: $companyViewModel.salaryString)
                        .onChange(of: companyViewModel.salaryString) { oldValue, newValue in
                            let filtered = DecimalFilter.filterDecimal(for: oldValue,
                                                                       newValue: newValue)
                            companyViewModel.salaryString = filtered
                            companyViewModel.salary = Decimal(string: companyViewModel.salaryString) ?? 0
                        }
                    
                    Spacer()
                    
                    HStack(spacing: 20) {
                        Button {
                            companyViewModel.showAlert = false
                        } label: {
                            Text("Отмена")
                        }
                        Button {
                            companyViewModel.createSalaryRequest(for: UserManager.shared.currentUser, from: companyViewModel.companyToSalary, salary: companyViewModel.salary)
                            companyViewModel.showAlert = false
                        } label: {
                            Text("Отправить")
                        }
                    }
                }
                .padding(20)
            }
        }
        .alert("Ошибка", isPresented: $companyViewModel.showErrorAlert) {
            Button("OK") {}
        } message: {
            Text(companyViewModel.errorMessage)
        }
        .alert("Успех", isPresented: $companyViewModel.showSuccessAlert) {
            Button("OK") {}
        } message: {
            Text("Заявка успешна отправлена, дождитесь подтверждения")
        }
    }
    
    @ViewBuilder
    private func companyUserList(company: Company?) -> some View {
        VStack {
            HStack {
                Spacer()
                Button {
                    showSheet = true
                } label: {
                    Text("Добавить сотрудника")
                }
                Spacer()
            }
            ScrollView {
                VStack {
                    if let company = company {
                        CompanyEmployeesList(company: company, onDelete: { userToDelete in
                            companyViewModel.deleteEmployer(user: userToDelete, from: company)
                        }, onSalaryRequest: { user in
                            viewModel.menuScreen = .slaryRequests(user)
                        })
                    }
                }
                .padding()
            }
        }
        .padding()
        .sheet(isPresented: $showSheet) {
            ZStack {
                LinearGradient(colors: [.cyan.opacity(0.8), .blue.opacity(0.8)], startPoint: .top, endPoint: .bottom)
                VStack {
                    Text("Выберите пользователя для добавления")
                        .font(.system(size: 18, weight: .bold))
                        .padding()
                    VStack(alignment: .center, spacing: 10) {
                        let freeUsers = viewModel.getUserWithoutCompany(users: Array(users))
                        ScrollView {
                            VStack {
                                ForEach(freeUsers, id: \.self) { user in
                                    UserAddRow(user: user, onClickAddUser: {
                                        companyViewModel.addEmployee(user: user, toCompany: company)
                                        showSheet = false
                                    })
                                }
                            }
                        }
                        Button(role: .cancel) {
                            showSheet = false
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
    private func salaryRequestView(user: User) -> some View {
        ScrollView {
            VStack {
                let requests: [SalaryRequest] = companyViewModel.getRequests(from: user, to: companyViewModel.selectedCompany)
                ForEach(requests, id:\.id) { request in
                    RequestRow(request: request,
                               onClickApprove: {
                        companyViewModel.createSalaryNotification(for: user, salary: request.salary as? Decimal ?? 0)
                        request.status = "Одобрено"
                        CoreDataManager.shared.save()
                    }, onClickReject: {
                        companyViewModel.createSalaryNotification(for: user, salary: -1)
                        request.status = "Отказано"
                        CoreDataManager.shared.save()
                    })
                }
            }
            .padding()
        }
    }
    
    @ViewBuilder
    private func logsView() -> some View {
        ScrollView {
            VStack {
                ForEach(logs) { log in
                    LogRow(log: log)
                }
            }
            .padding()
        }
    }
}

#Preview {
    MainView(appState: .constant(.main))
}
