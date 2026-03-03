struct CompanyRow: View {
    @ObservedObject var company: Company
    
    var onClickClients: () -> Void
    var onClickRequest: () -> Void
    
    var body: some View {
        VStack {
            HStack {
                VStack(alignment: .leading) {
                    Text(company.name ?? "ErrorName")
                }
                Spacer()
                VStack {
                    if UserManager.shared.currentUser?.role == UserRole.client.rawValue {
                        Button {
                            onClickRequest()
                        } label: {
                            Text("Подать заявку на зарплату")
                        }
                    } else {
                        Button {
                            onClickClients()
                        } label: {
                            Text("Сотрудники")
                        }
                    }
                }
            }
            .padding()
        }
        .listStyle()
    }
}
