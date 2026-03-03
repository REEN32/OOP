struct AddCompanyWindow: View {
    @StateObject private var companyViewModel: CompanyViewModel = CompanyViewModel()
    
    var onComplete: () -> Void
    
    @State private var name: String = ""
    
    var body: some View {
        ZStack {
            VStack {
                Text("Добавление компании")
                    .titleStyle()
                TextField("Введите название компании", text: $name)
                HStack(spacing: 20) {
                    Button {
                        companyViewModel.addCompany(name: name)
                        if !companyViewModel.showErrorAlert {
                            onComplete()
                        }
                    } label: {
                        Text("Добавить")
                    }
                    
                    Button {
                        onComplete()
                    } label: {
                        Text("Отмена")
                    }
                }
                .padding(.vertical, 5)
            }
            .padding()
        }
        .background(.thinMaterial)
        .clipShape(.rect(cornerRadius: 20))
        .padding(.horizontal, 20)
        .alert("Ошибка", isPresented: $companyViewModel.showErrorAlert) {
            Button("OK") {
                companyViewModel.showErrorAlert = false
            }
        } message: {
            Text(companyViewModel.errorMessage)
        }
    }
}
