struct MainView: View {
    @FetchRequest(sortDescriptors:
                    [NSSortDescriptor(keyPath: \User.role, ascending: true),
                     NSSortDescriptor(keyPath: \User.firstName, ascending: true)])
    private var users: FetchedResults<User>
    
    @State private var actualyUser: User? = UserManager.shared.currentUser
    @State private var menuScreen: MainScreens = .none
    @State private var errorMessage: String = ""
    @State private var showErrorAlert: Bool = false
    
    @Binding var appState: AppState
    
    var body: some View {
        ZStack {
            LinearGradient(colors: [.cyan, .blue], startPoint: .top, endPoint: .bottom)
            GeometryReader { proxy in
                HStack {
                    VStack(alignment: .leading,
                           spacing: 0) {
                        VStack(alignment: .leading) {
                            HStack {
                                Text("\(actualyUser?.firstName ?? "German") \(actualyUser?.lastName ?? "Miller")")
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
                            Text("(\(actualyUser?.rolName ?? "No Role"))")
                                .font(.system(size: 10,
                                        weight: .regular))
                        }
                        .padding()
                        
                        Divider()
                            .padding(.horizontal)
                        
                        VStack {
                            menuButtons(for: actualyUser?.role ?? 0)
                        }
                        .padding()
                        .frame(maxWidth: .infinity,
                               maxHeight: .infinity,
                               alignment: .topLeading)
                    }
                    .sideMenu(proxy: proxy)
                    
                    VStack {
                        switch menuScreen {
                        case .none:
                            EmptyView()
                        case .userList:
                            userListView()
                        }
                    }
                }
            }
        }
    }
    
    @ViewBuilder
    private func userListView() -> some View {
        ScrollView {
            VStack {
                ForEach(users, id:\.self) { user in
                    UserRow(user: user) {
                        deleteTapped(user)
                    } onChangeAccess: {
                        changeAccessTapped(user)
                    } onChangeRole: { newRole in
                        changeRoleTapped(user, role: newRole)
                    }
                }
            }
            .padding()
        }
        .alert("Ошибка", isPresented: $showErrorAlert) {
                    Button("OK", role: .cancel) { }
                } message: {
                    Text(errorMessage)
                }
    }
    
    @ViewBuilder
    private func menuButtons(for role: Int32) -> some View {
        let userRole = UserRole(rawValue: role) ?? .client
        
        switch userRole {
        case UserRole.admin:
            Button {
                menuScreen = .userList
            } label: {
                Text("Список пользователей")
                    .font(.system(size: 10))
                    .frame(maxWidth: .infinity)
            }
        case UserRole.manager:
            Button {
                menuScreen = .userList
            } label: {
                Text("Список пользователей")
                    .font(.system(size: 10))
                    .frame(maxWidth: .infinity)
            }
        case UserRole.client:
                EmptyView()
        }
    }
    
    private func deleteTapped(_ user: User) {
        do {
           try UserManager.shared.deleteUser(user)
        } catch UserListExeption.attemptDeleteAdmin {
            showError("Нельзя удалить администратора")
        } catch {
            print("Unexpected error: \(error)")
        }
    }
    
    private func changeAccessTapped(_ user: User) {
        do {
           try UserManager.shared.changeAccess(user)
        } catch UserListExeption.changeAdmin {
            showError("Нельзя изменять администратора")
        } catch {
            print("Unexpected error: \(error)")
        }
    }
    
    private func changeRoleTapped(_ user: User, role: Int32) {
        do {
           try UserManager.shared.changeRole(user, role: role)
            if role == UserRole.manager.rawValue && user.isApproved == false {
                try UserManager.shared.changeAccess(user)
            }
        } catch UserListExeption.changeAdmin {
            showError("Нельзя изменять администратора")
        } catch {
            print("Unexpected error: \(error)")
        }
    }
    
    func showError(_ text: String) {
        self.errorMessage = text
        showErrorAlert = true
    }
}

#Preview {
    MainView(appState: .constant(.main))
}
