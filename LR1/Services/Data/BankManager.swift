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
}
