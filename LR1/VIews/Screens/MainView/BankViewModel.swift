import Combine

class BankViewModel: ObservableObject {
    @Published var name = ""
    @Published var errorMessage: String = ""
    @Published var showErrorAlert: Bool = false
    
    func createBank(name: String) {
        guard !name.isEmpty else {
            errorMessage = "Введите название банка"
            showErrorAlert = true
            return
        }
        
        BankManager.shared.addBank(name: name)
    }
}
