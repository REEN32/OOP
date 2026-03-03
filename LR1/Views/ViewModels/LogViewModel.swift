class LogViewModel {
    func undoTransfer(log: ActionLog) {
        guard let sourceURI = log.source,
              let targetURI = log.target,
              let amount = log.amount as? Decimal else { return }

        let sender = CoreDataManager.shared.findObject(by: sourceURI) as? Accountable
        let receiver = CoreDataManager.shared.findObject(by: targetURI) as? Accountable

        if let sender = sender, let receiver = receiver {
            sender.swiftBalance += amount
            receiver.swiftBalance -= amount
            
            CoreDataManager.shared.context.delete(log)
            CoreDataManager.shared.save()
        }
    }
    
    func undoAccessChange(log: ActionLog) {
        guard let userURI = log.target else { return }

        if let user = CoreDataManager.shared.findObject(by: userURI) as? User {
                user.isApproved.toggle()
                
                CoreDataManager.shared.context.delete(log)
                CoreDataManager.shared.save()
        }
    }
    
    func undoAccountBlock(log: ActionLog) {
        guard let accountURI = log.target else { return }

        if let account = CoreDataManager.shared.findObject(by: accountURI) as? Accountable {
            account.isBlock.toggle()
            
            CoreDataManager.shared.context.delete(log)
            CoreDataManager.shared.save()
            
        }
    }
    
    func undoSalaryRequest(log: ActionLog) {
        guard let requestURI = log.target else { return }

        if let request = CoreDataManager.shared.findObject(by: requestURI) as? SalaryRequest {
            CoreDataManager.shared.context.delete(request)
            
            CoreDataManager.shared.context.delete(log)
            
            CoreDataManager.shared.save()
        }
    }
    
    func undoAddEmployee(log: ActionLog) {
        guard let userURI = log.target, let companyURI = log.source else { return }

        let user = CoreDataManager.shared.findObject(by: userURI) as? User
        let company = CoreDataManager.shared.findObject(by: companyURI) as? Company

        if let user = user, let _ = company {
            user.company = nil
            
            CoreDataManager.shared.context.delete(log)
            CoreDataManager.shared.save()
            
        }
    }
    
    func undoDeleteEmployee(log: ActionLog) {
        guard let userURI = log.target, let companyURI = log.source else { return }

        let user = CoreDataManager.shared.findObject(by: userURI) as? User
        let company = CoreDataManager.shared.findObject(by: companyURI) as? Company

        if let user = user, let company = company {
            user.company = company
            
            CoreDataManager.shared.context.delete(log)
            CoreDataManager.shared.save()
        }
    }
}
