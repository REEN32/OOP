struct CompanyUserRow: View {
    @ObservedObject var employer: User
    
    var onClickDelete: () -> Void
    var onCLickSalaryRequest: () -> Void

    var body: some View {
        VStack {
            HStack {
                VStack(alignment: .leading ,spacing: 5) {
                    Text("\(employer.firstName ?? "ErrorFirstName") \(employer.lastName ?? "ErrorLastName")")
                }
                
                Spacer()
                
                VStack {
                    Button {
                        onCLickSalaryRequest()
                    } label: {
                        Text("Заявки")
                            .font(.system(size: 16))
                            .frame(maxWidth: 160)
                    }
                    
                    Button {
                        onClickDelete()
                    } label: {
                        Text("Удалить сотрудника")
                            .font(.system(size: 16))
                            .frame(maxWidth: 160)
                    }
                    
                }
            }
            .padding()
        }
        .listStyle()
    }
}
