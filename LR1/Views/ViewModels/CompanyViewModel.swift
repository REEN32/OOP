import Combine

class CompanyViewModel: ObservableObject {
    @Published var errorMessage: String = ""
    @Published var showErrorAlert: Bool = false
    @Published var showAlert: Bool = false
    @Published var companyToSalary: Company? = nil
    @Published var salary: Decimal = 0
    @Published var salaryString: String = ""
    @Published var showSuccessAlert: Bool = false
    @Published var selectedCompany: Company? = nil
    
    func addCompany(name: String) {
        guard !name.isEmpty else {
            errorMessage = "Введите названия компании"
            showErrorAlert = true
            return
        }
        CompanyManager.shared.createCompany(name: name)
    }
    
    func addEmployee(user: User, toCompany company: Company?) {
        if let company = company {
            CompanyManager.shared.addEmloyer(user, toCompany: company)
            
            LogManager.shared.logAddEmployee(
                        user: user,
                        company: company
                    )
        }
    }
    
    func deleteEmployer(user: User, from: Company) {
        CompanyManager.shared.deleteEmployer(user, from: from)
        LogManager.shared.logDeleteEmployee(
                user: user,
                company: from
            )
    }
    
    func createSalaryRequest(for user: User?, from company: Company?, salary: Decimal) {
        guard salary > 0 else {
            errorMessage = "Неверна указана зарплата"
            showErrorAlert = true
            return
        }
        if let user = user, let company = company {
            CompanyManager.shared.createSalaryRequest(for: user, from: company, salary: salary)
        }
        showSuccessAlert = true
    }
    
    func getRequests(from user: User, to company: Company?) -> [SalaryRequest] {
        if let company = company {
           return  CompanyManager.shared.getRequests(from: user, to: company)
        }
        return []
    }
    
    func createSalaryNotification(for user: User, salary: Decimal) {
        user.salary = salary as NSDecimalNumber
        user.newNotification = true
        CoreDataManager.shared.save()
    }
}
