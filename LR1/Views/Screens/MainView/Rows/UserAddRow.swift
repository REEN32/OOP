struct UserAddRow: View {
    @ObservedObject var user: User
    
    var onClickAddUser: () -> Void
    
    var body: some View {
        VStack {
            VStack {
                HStack {
                    VStack(alignment: .leading ,spacing: 5) {
                        Text("\(user.firstName ?? "ErrorName") \(user.lastName ?? "ErrorLastName")")
                    }
                    
                    Spacer()
                    
                    VStack {
                        Button {
                            onClickAddUser()
                        } label: {
                            Text("Добавить")
                        }
                    }
                }
                .padding()
            }
            .listStyle()
        }
    }
}
