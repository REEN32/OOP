class BankManager {
    static let shared = BankManager()
    private let context = CoreDataManager.shared.context
    
    func getAllBanks() -> [Bank] {
        let request: NSFetchRequest<Bank> = Bank.fetchRequest()
        do {
            return try context.fetch(request)
        } catch {
            print("Erorr fetching banks: \(error)")
            return []
        }
    }
    
    func addBank(name: String) {
        let bank = Bank(context: context)
        bank.name = name
        bank.id = UUID()
        CoreDataManager.shared.save()
    }
    
    func deleteBank(_ bank: Bank) {
        context.delete(bank)
        CoreDataManager.shared.save()
    }
    
    func openAccount(for user: User, in bank: Bank) {
        let account = Account(context: context)
        account.id = UUID()
        account.bank = bank
        account.owner = user
        account.balance = 100.0
        account.createdDate = Date()
        account.isOpen = true
        account.isBlocked = false
        account.number = generateNumber()
        CoreDataManager.shared.save()
    }
    
    func openDeposit(for user: User, in bank: Bank, month: Int, percent: Decimal) {
        let deposit = Deposit(context: context)
        deposit.id = UUID()
        deposit.bank = bank
        deposit.owner = user
        deposit.balance = 100.0
        deposit.startDate = Date()
        deposit.endDate = Calendar.current.date(byAdding: .month, value: month, to: Date()) ?? Date()
        deposit.interestRate = percent as NSDecimalNumber
        deposit.isOpen = true
        deposit.canDeposit = true
        deposit.isBlocked = false
        deposit.number = generateNumber()
        deposit.lastPercentDate = Date()
        CoreDataManager.shared.save()
    }
    
    func deleteAccount(_ account: Account) {
        account.isOpen = false
        CoreDataManager.shared.save()
    }
    
    func deleteDeposit(_ deposit: Deposit) {
        deposit.isOpen = false
        CoreDataManager.shared.save()
    }
    
    private func generateNumber() -> String {
        var isUnique: Bool = false
        var number: String = ""
        while !isUnique {
            number = ""
            for _ in 0..<28 {
                number += String(Int.random(in: 0...9))
            }
            let requestAccount: NSFetchRequest<Account> = Account.fetchRequest()
            requestAccount.predicate = NSPredicate(format: "number == %@", number)
            let requestDeposit: NSFetchRequest<Deposit> = Deposit.fetchRequest()
            requestDeposit.predicate = NSPredicate(format: "number == %@", number)
            do {
                let accountCount = try context.count(for: requestAccount)
                let depositCount = try context.count(for: requestDeposit)
                
                if accountCount == 0 && depositCount == 0 {
                    isUnique = true
                }
            } catch {
                break
            }
        }
        return number
    }
    
    func findAccount(byNumber: String) throws -> Account? {
        let request: NSFetchRequest<Account> = Account.fetchRequest()
        request.predicate = NSPredicate(format: "number == %@ AND isOpen == YES", byNumber)
        do {
            return try context.fetch(request).first
        } catch {
            throw TransferExeption.unknownAccount
        }
    }
    
    func findDeposit(byNumber: String) throws -> Deposit? {
        let request: NSFetchRequest<Deposit> = Deposit.fetchRequest()
        request.predicate = NSPredicate(format: "number == %@ AND isOpen == YES", byNumber)
        do {
            return try context.fetch(request).first
        } catch {
            throw TransferExeption.unknownAccount
        }
    }
    
    func findAnyAccount(byNumber number: String) throws -> Accountable {
        let accountRequest: NSFetchRequest<Account> = Account.fetchRequest()
        accountRequest.predicate = NSPredicate(format: "number == %@ AND isOpen == YES", number)
        
        let depositRequest: NSFetchRequest<Deposit> = Deposit.fetchRequest()
        depositRequest.predicate = NSPredicate(format: "number == %@ AND isOpen == YES", number)
        
        do {
            if let account = try context.fetch(accountRequest).first {
                return account
            }
            
            if let deposit = try context.fetch(depositRequest).first {
                return deposit
            }
            
            throw TransferExeption.unknownAccount
        } catch {
            throw TransferExeption.unknownAccount
        }
    }
    
    func transferBalance(from: Accountable, to: Accountable, amount: Decimal) throws {
        guard from !== to else { throw TransferExeption.unknownAccount }
        guard from.swiftBalance >= amount else { throw TransferExeption.lackOfMoney }
        guard amount > 0 else { throw TransferExeption.transferUncorrectValue }
        if let dep = to as? Deposit {
            if !dep.canDeposit {
                throw TransferExeption.secondDeposit
            }
        }
        guard from.isBlock == false else { throw TransferExeption.accoutBlocked }
        
        from.swiftBalance -= amount
        to.swiftBalance += amount
        
        let newTransfer = Transaction(context: context)
        newTransfer.id = UUID()
        newTransfer.date = Date()
        newTransfer.amount = amount as NSDecimalNumber
        newTransfer.category = "Перевод"
        
        if let fromAcc = from as? Account { newTransfer.fromAccount = fromAcc }
        if let toAcc = to as? Account { newTransfer.toAccount = toAcc }
        
        if let fromDep = from as? Deposit { newTransfer.fromDeposit = fromDep }
        if let toDep = to as? Deposit { newTransfer.toDeposit = toDep; toDep.canDeposit = false }
        
        CoreDataManager.shared.save()
    }
    
    func transferSalary(to: Accountable, salary: Decimal) throws {
        guard salary > 0 else { throw TransferExeption.transferUncorrectValue }
        if let _ = to as? Deposit {
            throw TransferExeption.depositExeption
        }
        to.swiftBalance += salary
        
        let newTransfer = Transaction(context: context)
        newTransfer.id = UUID()
        newTransfer.date = Date()
        newTransfer.amount = salary as NSDecimalNumber
        newTransfer.category = "Зарплата"
    
        if let toAcc = to as? Account { newTransfer.toAccount = toAcc }
        
        CoreDataManager.shared.save()
    }
    
    private func depositPercent(_ deposit: Deposit) {
        let lastDate = deposit.lastPercentDate ?? Date()
        let currentDate = Date()
        let increaseTime: TimeInterval = 600
        let timeInterval = currentDate.timeIntervalSince(lastDate)
        let countOfPercent = Int(timeInterval / increaseTime)
        
        if countOfPercent > 0 {
            let percent = (deposit.interestRate as? Decimal ?? 0) / (Decimal(12.0) * Decimal(100))
            for i in 1...countOfPercent {
                let moneyToAdd = deposit.swiftBalance * percent
                deposit.swiftBalance += moneyToAdd
                
                if moneyToAdd > 0 {
                    let newTransfer = Transaction(context: context)
                    newTransfer.amount = moneyToAdd as NSDecimalNumber
                    newTransfer.id = UUID()
                    newTransfer.category = "Капитализация"
                    newTransfer.date = Date().addingTimeInterval(-(Double((countOfPercent - i)) * increaseTime))
                    newTransfer.toDeposit = deposit
                }
            }
            
            deposit.lastPercentDate = lastDate.addingTimeInterval(increaseTime * Double(countOfPercent))
            CoreDataManager.shared.save()
        }
    }
    
    func refreshAllDepositPercent() {
        let request: NSFetchRequest<Deposit> = Deposit.fetchRequest()
        request.predicate = NSPredicate(format: "isOpen == YES")
        do {
            let deposits = try context.fetch(request)
            
            for deposit in deposits {
                depositPercent(deposit)
            }
            CoreDataManager.shared.save()
        } catch {
            print("Ошибка начисления процентов: \(error)")
        }
    }
    
    func blockUnblockAccout(_ account: Accountable) {
        if account.isBlock {
            account.isBlock = false
        } else {
            account.isBlock = true
        }
        
        CoreDataManager.shared.save()
        
        LogManager.shared.logAccountBlockStatus(
                account: account
            )
    }
}
