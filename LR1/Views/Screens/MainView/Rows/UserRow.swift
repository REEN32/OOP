struct UserRow: View {
    @ObservedObject var user: User
        
    var actualyUserRole: Int32
    var onDelete: () -> Void
    var onChangeAccess: () -> Void
    var onChangeRole: (Int32) -> Void
    var onShowAccounts: () -> Void
    
    @State private var newRole: Int32? = nil
    @State private var showDialog: Bool = false
    
    var body: some View {
        VStack {
            HStack {
                VStack(alignment: .leading ,spacing: 5) {
                    Text("\(user.firstName ?? "ErrorFirstName") \(user.lastName ?? "ErrorLastName")")
                    Text("login: \(user.login ?? "ErrorLogin")")
                    HStack {
                        Text(user.rolName)
                        Text(user.isApproved
                             ? "Подтверждён"
                             :  "Не подтверждён")
                    }
                }
                
                Spacer()
                
                if actualyUserRole == UserRole.admin.rawValue {
                    VStack {
                        HStack {
                            Button {
                                showDialog = true
                            } label: {
                                Text("Назначить роль")
                                    .font(.system(size: 10))
                            }
                            
                            Button {
                                onChangeAccess()
                            } label: {
                                Text("Изменить доступ")
                                    .font(.system(size: 10))
                            }
                        }
                        
                        Button(role: .destructive) {
                            onDelete()
                        } label: {
                            Text("Удалить пользователя")
                                .foregroundColor(.red)
                        }
                    }
                } else {
                    VStack {
                        Button {
                            onChangeAccess()
                        } label: {
                            Text("Изменить доступ")
                                .font(.system(size: 16))
                                .frame(maxWidth: 160)
                        }
                        
                        Button {
                            onShowAccounts()
                        } label: {
                            Text("История счетов")
                                .font(.system(size: 16))
                                .frame(maxWidth: 160)
                        }
                    }
                }
                
                
            }
            .padding()
        }
        .listStyle()
        .confirmationDialog("Назначение роли", isPresented: $showDialog, titleVisibility: .visible) {
            Button {
                onChangeRole(UserRole.manager.rawValue)
            } label: {
                Text("Менеджер")
            }
            Button {
                onChangeRole(UserRole.client.rawValue)
            } label: {
                Text("Пользователь")
            }
        } message: {
            Text("Выберите роль")
        }
    }
    
    
}
