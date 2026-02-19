import CryptoKit

class UserManager {
    static let shared = UserManager()
    
    private let context = CoreDataManager.shared.context
    
    private(set) var currentUser: User?
    
    private func hashPassword(_ password: String) -> String {
        let data = Data(password.utf8)
        let digset = SHA256.hash(data: data)
        return digset.compactMap { String(format: "%02x", $0) }.joined()
    }
    
    func createUser(firstName: String, lastName: String, login: String, password: String, role: Int32, isApproved: Bool) throws {
        let request: NSFetchRequest<User> = User.fetchRequest()
        request.predicate = NSPredicate(format: "login == %@", login)
        do {
            let result = try context.fetch(request)
            print("DEBUG: \(result)")
            if !result.isEmpty {
                throw RegistrationExeption.userAlreadyExists
            }
        } catch let error as RegistrationExeption {
            throw error
        } catch {
            print("CoreDataError: \(error)")
        }
        
        let user = User(context: context)
        let id = UUID()
        user.id = id
        user.firstName = firstName
        user.lastName = lastName
        user.login = login
        user.password = hashPassword(password)
        user.role = role
        user.isApproved = isApproved
        CoreDataManager.shared.save()
    }
    
    func deleteUser(_ user: User) throws {
        guard user.role != 0 else { throw UserListExeption.attemptDeleteAdmin }
        context.delete(user)
        CoreDataManager.shared.save()
    }
    
    func createAdminIfNeeded() {
        if getUsers().isEmpty {
            let password = ProcessInfo.processInfo.environment["ADMIN_PASSWORD"]
            
            try? createUser(firstName: "German",
                            lastName: "Miller",
                            login: "admin",
                            password: password!,
                            role: UserRole.admin.rawValue,
                            isApproved: true)
        }
    }
    
    func getUsers() -> [User] {
        let request: NSFetchRequest<User> = User.fetchRequest()
        request.returnsObjectsAsFaults = false
        do {
            return try context.fetch(request)
        } catch {
            print("Erorr fetching users \(error)")
            return []
        }
    }
    
    func login(login: String, password: String) throws -> Bool {
        let request: NSFetchRequest<User> = User.fetchRequest()
        request.predicate = NSPredicate(format: "login == %@", login)
        
        let user = try context.fetch(request)
        
        guard let user = user.first else {
            throw LoginExeption.userNotFound
        }
        
        guard user.isApproved else {
            throw LoginExeption.nonApprovedUser
        }
        
        let password = hashPassword(password)
        guard user.password == password else {
            throw LoginExeption.wrongPassword
        }
        
        self.currentUser = user
        return true
    }
    
    func changeAccess(_ user: User) throws {
        guard user.role != 0 else { throw UserListExeption.changeAdmin }
        guard user.role != self.currentUser?.role else { throw UserListExeption.noAccessToChange } // ``````````
        user.isApproved.toggle()
        CoreDataManager.shared.save()
    }
    
    func changeRole(_ user: User, role: Int32) throws {
        guard user.role != 0 else { throw UserListExeption.changeAdmin }
        user.role = role
        CoreDataManager.shared.save()
    }
}
