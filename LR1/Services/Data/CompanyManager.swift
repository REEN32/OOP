class CompanyManager {
    static let shared = CompanyManager()
    private let context = CoreDataManager.shared.context
    
    func createCompany(name: String) {
        let company = Company(context: context)
        company.id = UUID()
        company.name = name
        CoreDataManager.shared.save()
    }
    
    func getCompanyEmployers(company: Company) -> [User] {
        let employersSet = company.employers as? Set<User> ?? []
        return Array(employersSet).sorted { (a: User, b: User) -> Bool in
            return (a.firstName ?? "") < (b.firstName ?? "")
        }
    }
    
    func addEmloyer(_ user: User, toCompany company: Company) {
        user.company = company
        CoreDataManager.shared.save()
    }
    
    func deleteEmployer(_ user: User, from company: Company) {      //Удалять все salaryRequest ри удалении работника
        user.company = nil
        CoreDataManager.shared.save()
    }
    
    func createSalaryRequest(for user: User, from company: Company, salary: Decimal) {
        let salaryRequest = SalaryRequest(context: context)
        salaryRequest.id = UUID()
        salaryRequest.client = user
        salaryRequest.company = company
        salaryRequest.status = "На рассмотрении"
        salaryRequest.salary = salary as NSDecimalNumber
        salaryRequest.date = Date()
        CoreDataManager.shared.save()
        
        LogManager.shared.logSalaryRequest(
                request: salaryRequest
            )
    }
    
    func getRequests(from client: User, to company: Company) -> [SalaryRequest] {
        let allRequests = client.salaryRequest as? Set<SalaryRequest> ?? []
            
            return allRequests
                .filter { $0.company == company }
                .sorted { ($0.date ?? Date()) > ($1.date ?? Date()) }
    }
}
