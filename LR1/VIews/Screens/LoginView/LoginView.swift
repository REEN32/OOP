struct LoginView: View {
    @State private var login: String = ""
    @State private var password: String = ""
    @State private var showErrorAlert: Bool = false
    @State private var errorMessage: String = ""
    
    @Binding var appState: AppState
    
    var isFormValid: Bool {
        !(login.isEmpty || password.isEmpty)
    }
    
    var body: some View {
        ZStack {
            Color.gray
            VStack {
                Text("Вход")
                    .titleStyle()
                    .padding(20)
                Spacer()
                VStack {
                    Group {
                        TextField("Логин", text: $login)
                        SecureField("Пароль", text: $password)
                    }
                    .frame(maxWidth: 300)
                    Button {
//                        print(UserManager.shared.getUsers())
//                        CoreDataManager.shared.deleteAllCoreData()
                        loginTapped()
                    } label: {
                        Text("Войти")
                            .foregroundStyle(.white)
                    }
                    .background(isFormValid ? .blue : .gray)
                    .clipShape(.capsule)
                    .padding(10)
                    .disabled(!isFormValid)
                    Button {
                        print(UserManager.shared.getUsers())
                        appState = .registration
                    } label: {
                        Text("Зарегистрироваться")
                            .foregroundStyle(.secondary)
                            .font(.system(size: 12))
                    }
                    .buttonStyle(.plain)
                }
                .padding(20)
                .background(.ultraThinMaterial.opacity(0.3))
                .clipShape(.rect(cornerRadius: 20))
                
                Spacer()
            }
        }
        .alert("Ошибка входа", isPresented: $showErrorAlert) {
                    Button("OK", role: .cancel) { }
                } message: {
                    Text(errorMessage)
                }
    }
    
    func loginTapped() {
        do {
            let loginResult = try UserManager.shared.login(login: login, password: password)
            if loginResult {
                appState = .main
            }
        } catch LoginExeption.nonApprovedUser {
            showError("Ваш аккаунт еще не подтвержден менеджером")
        } catch LoginExeption.wrongPassword {
            showError("Неверный пароль")
        } catch LoginExeption.userNotFound {
            showError("Пользователь не найден")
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
    LoginView(appState: .constant(.login))
}
