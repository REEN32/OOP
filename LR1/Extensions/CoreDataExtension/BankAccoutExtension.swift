extension Bank {
    func accounts(for user: User) -> [Account] {
        let allAccounts = self.accounts as? Set<Account> ?? []
        
        return allAccounts
            .filter { $0.owner == user && $0.isOpen == true }
            .sorted { $0.createdDate ?? Date() < $1.createdDate ?? Date() }
    }
    
    func deposits(for user: User) -> [Deposit] {
        let allDeposits = self.deposits as? Set<Deposit> ?? []
        
        return allDeposits
            .filter { $0.owner == user && $0.isOpen == true }
            .sorted { $0.startDate ?? Date() < $1.startDate ?? Date() }
    }
}

