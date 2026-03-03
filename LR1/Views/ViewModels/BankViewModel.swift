import Combine

class BankViewModel: ObservableObject {
    @Published var name = ""
    @Published var errorMessage: String = ""
    @Published var showErrorAlert: Bool = false
    @Published var showAlert: Bool = false
    @Published var showSuccessAlert: Bool = false
    @Published var accountToDelete: Account?
    @Published var depositToDelete: Deposit?
    @Published var isDeletedAccount: Bool = false
    
    func createBank(name: String) {
        guard !name.isEmpty else {
            errorMessage = "Введите название банка"
            showErrorAlert = true
            return
        }
        
        BankManager.shared.addBank(name: name)
    }
    
    func openAccount(for user: User?, in bank: Bank?) {
        guard let user, let bank else {
            errorMessage = "Не удалось открыть счет"
            showErrorAlert = true
            return
        }
        BankManager.shared.openAccount(for: user, in: bank)
        
        LogManager.shared.logAccountOpening(user: user, bank: bank)
    }
    
    func openDeposit(for user: User?, in bank: Bank?, month: Int, percent: Decimal) {
        guard let user, let bank else {
            errorMessage = "Не удалось открыть вклад"
            showErrorAlert = true
            return
        }
        BankManager.shared.openDeposit(for: user, in: bank, month: month, percent: percent)
        
        LogManager.shared.logDepositOpening(user: user, bank: bank)
    }
    
    func confirmDeleteAccount(_ account: Account) {
        accountToDelete = account
        isDeletedAccount = true
        showAlert = true
    }
    
    func deleteAccount() {
        guard let accountToDelete else {
            errorMessage = "Ошибка удаления счёта"
            showErrorAlert = true
            return
        }
        guard accountToDelete.balance == 0 else {
            errorMessage = "Ошибка удаления счёта, баланс должен быть пуст"
            showErrorAlert = true
            return
        }
        BankManager.shared.deleteAccount(accountToDelete)
    }
    
    func confirmDeleteDeposit(_ deposit: Deposit) {
        depositToDelete = deposit
        isDeletedAccount = false
        showAlert = true
    }
    
    func deleteDeposit() {
        guard let depositToDelete else {
            errorMessage = "Ошибка удаления депозита"
            showErrorAlert = true
            return
        }
        guard depositToDelete.balance == 0 else {
            errorMessage = "Ошибка удаления вклада, баланс должен быть пуст"
            showErrorAlert = true
            return
        }
        BankManager.shared.deleteDeposit(depositToDelete)
    }
    
    func transferMoney(from: Accountable, toNumber number: String, amount: Decimal) {
        do {
            let receiver = try BankManager.shared.findAnyAccount(byNumber: number)
            try BankManager.shared.transferBalance(from: from, to: receiver, amount: amount)
            
            LogManager.shared.logTransfer(
                        from: from,
                        to: receiver,
                        amount: amount)
            
            showSuccessAlert = true
        } catch TransferExeption.lackOfMoney {
            errorMessage = "Недостаточно средств для перевода"
            showErrorAlert = true
        } catch TransferExeption.transferUncorrectValue {
            errorMessage = "Некорректная сумма перевода"
            showErrorAlert = true
        } catch TransferExeption.unknownAccount {
            errorMessage = "Неизвестный счёт"
            showErrorAlert = true
        } catch TransferExeption.secondDeposit {
            errorMessage = "Невозможно повторно пополнить вклад"
            showErrorAlert = true
        } catch TransferExeption.accoutBlocked {
            errorMessage = "Аккаунт заблокирован, перевод невозможен"
            showErrorAlert = true
        } catch {
            errorMessage = "Неизвесная ошибка"
            showErrorAlert = true
        }
    }
    
    func transferSalary(toNumber number: String, salary: Decimal) {
        do {
            let receiver = try BankManager.shared.findAnyAccount(byNumber: number)
            try BankManager.shared.transferSalary(to: receiver, salary: salary)
            showSuccessAlert = true
        } catch TransferExeption.transferUncorrectValue {
            errorMessage = "Некорректная сумма перевода"
            showErrorAlert = true
        } catch TransferExeption.depositExeption {
            errorMessage = "Невозможно пополнить депозитный счёт"
            showErrorAlert = true
        } catch {
            errorMessage = "Неизвесная ошибка"
            showErrorAlert = true
        }
    }
}
