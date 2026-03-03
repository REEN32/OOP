struct RegistrationView: View {
    @State private var login: String = ""
    @State private var password: String = ""
    @State private var firstName: String = ""
    @State private var lastName: String = ""
    
    @State private var message: String = ""
    @State private var showErrorAlert: Bool = false
    @State private var showAlert: Bool = false
    
    @Binding var appState: AppState
    
    var isFormValid: Bool {
        !(firstName.isEmpty || lastName.isEmpty || login.isEmpty || password.isEmpty)
    }
    
    var body: some View {
        ZStack {
            Color.gray
            VStack {
                Text("Регистрация")
                    .titleStyle()
                    .padding(20)
                Spacer()
                VStack {
                    Group {
                        TextField("Имя", text: $firstName)
                        TextField("Фамилия", text: $lastName)
                        TextField("Логин", text: $login)
                        SecureField("Пароль", text: $password)
                    }
                    .frame(maxWidth: 300)
                    Button {
                        do {
                            try UserManager.shared.createUser(
                                    firstName: firstName,
                                    lastName: lastName,
                                    login: login,
                                    password: password,
                                    role: UserRole.client.rawValue,
                                    isApproved: false)
                            showAlert("Ваш аккаунт успешно зарегестрирован, дождитесь подтверждения менеджера")
                        } catch RegistrationExeption.userAlreadyExists {
                            showErrorAlert("Такой логин уже существует")
                        } catch {
                            print("Unexpected error registration: \(error)")
                        }
                            
                    } label: {
                        Text("Зарегистрироваться")
                            .foregroundStyle(.white)
                    }
                    .background(isFormValid ? .blue : .gray)
                    .clipShape(.capsule)
                    .padding(10)
                    .disabled(!isFormValid)
                    Button {
                        print(UserManager.shared.getUsers())
                        appState = .login
                    } label: {
                        Text("Войти")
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
        .alert("Ошибка", isPresented: $showErrorAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(message)
        }
        .alert("Успех", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(message)
        }
    }
    
    func showErrorAlert(_ text: String) {
        self.message = text
        showAlert = true
    }
    
    func showAlert(_ text: String) {
        self.message = text
        showAlert = true
    }
}

#Preview {
    RegistrationView(appState: .constant(.registration))
}
