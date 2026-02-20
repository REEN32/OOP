struct AddBankWindow: View {
    @StateObject private var bankViewModel: BankViewModel = BankViewModel()
    
    var onComplete: () -> Void
    
    @State private var name: String = ""
    
    var body: some View {
        ZStack {
            VStack {
                Text("Добавление банка")
                    .titleStyle()
                TextField("Введите название банка", text: $name)
                HStack(spacing: 20) {
                    Button {
                        bankViewModel.createBank(name: name)
                        if !bankViewModel.showErrorAlert {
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
        .alert("Ошибка", isPresented: $bankViewModel.showErrorAlert) {
            Button("OK") {
                bankViewModel.showErrorAlert = false
            }
        } message: {
            Text(bankViewModel.errorMessage)
        }
    }
}
