class LogManager {
    static let shared = LogManager()
    private let context = CoreDataManager.shared.context
    
    func createLog(type: String, details: String, initiator: User?, target: NSManagedObject?, amount: Decimal = 0) {
        let log = ActionLog(context: context)
        log.id = UUID()
        log.actionType = type
        log.details = details
        log.initiar = initiator?.objectID.uriRepresentation().absoluteString
        log.target = target?.objectID.uriRepresentation().absoluteString
        log.amount = amount as NSDecimalNumber
        CoreDataManager.shared.save()
    }
    
    func logTransfer(from: Accountable, to: Accountable, amount: Decimal) {
        let log = ActionLog(context: context)
        log.id = UUID()
        log.date = Date()
        log.actionType = "MoneyTransfer"
        log.amount = amount as NSDecimalNumber
        
        log.source = (from as? NSManagedObject)?.objectID.uriRepresentation().absoluteString
        log.target = (to as? NSManagedObject)?.objectID.uriRepresentation().absoluteString
        
        let fromNum = from.number ?? "???"
        let toNum = to.number ?? "???"
        log.details = "Перевод: \(amount) со счета \(fromNum) на счет \(toNum)"
        
        CoreDataManager.shared.save()
    }
    
    func logAccessChange(targetUser: User) {
        let log = ActionLog(context: context)
        log.id = UUID()
        log.date = Date()
        log.actionType = "ChangeAccess"
        log.target = targetUser.objectID.uriRepresentation().absoluteString
        let status = targetUser.isApproved ? "Подтвержден" : "Снят с подтверждения"
        log.details = "Изменен статус для \(targetUser.firstName ?? "User"): \(status)"
        log.source = targetUser.isApproved ? "true" : "false"
        
        CoreDataManager.shared.save()
    }
    
    func logAccountBlockStatus(account: Accountable) {
        let context = CoreDataManager.shared.context
        let log = ActionLog(context: context)
        
        log.id = UUID()
        log.date = Date()
        log.actionType = "AccountBlockChange"
        
        log.target = (account as? NSManagedObject)?.objectID.uriRepresentation().absoluteString
        
        let status = account.isBlock ? "Заблокирован" : "Разблокирован"
        let accNumber = account.number ?? "ErrorNumber"
        log.details = "Изменен статус счета \(accNumber): \(status)"
        
        log.source = account.isBlock ? "true" : "false"
        
        CoreDataManager.shared.save()
    }
    
    func logSalaryRequest(request: SalaryRequest) {
        let context = CoreDataManager.shared.context
        let log = ActionLog(context: context)
        
        log.id = UUID()
        log.date = Date()
        log.actionType = "SalaryRequestCreate"
        
        log.target = request.objectID.uriRepresentation().absoluteString
        
        let companyName = request.company?.name ?? "компанию"
        let amount = request.salary?.description ?? "0"
        log.details = "Создана заявка на зарплату (\(amount)) в \(companyName)"
        
        log.amount = request.salary
        
        CoreDataManager.shared.save()
    }
    
    func logAccountOpening(user: User, bank: Bank) {
        let context = CoreDataManager.shared.context
        let log = ActionLog(context: context)
        
        log.id = UUID()
        log.date = Date()
        log.actionType = "AccountOpening"
        
        log.target = bank.objectID.uriRepresentation().absoluteString
        log.initiar = user.objectID.uriRepresentation().absoluteString
        
        log.details = "Пользователь \(user.firstName ?? "User") открыл новый счет в банке \(bank.name ?? "Unknown")"
        
        CoreDataManager.shared.save()
    }
    
    func logDepositOpening(user: User, bank: Bank) {
        let context = CoreDataManager.shared.context
        let log = ActionLog(context: context)
        
        log.id = UUID()
        log.date = Date()
        log.actionType = "DepositOpening"
        
        log.target = bank.objectID.uriRepresentation().absoluteString
        log.initiar = user.objectID.uriRepresentation().absoluteString
        
        log.details = "Пользователь \(user.firstName ?? "User") открыл новый вклад в банке \(bank.name ?? "Unknown")"
        
        CoreDataManager.shared.save()
    }
    
    func logAddEmployee(user: User, company: Company) {
        let context = CoreDataManager.shared.context
        let log = ActionLog(context: context)
        
        log.id = UUID()
        log.date = Date()
        log.actionType = "AddEmployee"
        
        log.target = user.objectID.uriRepresentation().absoluteString
        log.source = company.objectID.uriRepresentation().absoluteString
        
        log.details = "Сотрудник \(user.firstName ?? "User") добавлен в компанию \(company.name ?? "Company")"
        
        CoreDataManager.shared.save()
    }
    
    func logDeleteEmployee(user: User, company: Company) {
        let context = CoreDataManager.shared.context
        let log = ActionLog(context: context)
        
        log.id = UUID()
        log.date = Date()
        log.actionType = "DeleteEmployee"
        
        log.target = user.objectID.uriRepresentation().absoluteString
        log.source = company.objectID.uriRepresentation().absoluteString
        
        log.details = "Сотрудник \(user.firstName ?? "User") удален из компании \(company.name ?? "Company")"
        
        CoreDataManager.shared.save()
    }
}
