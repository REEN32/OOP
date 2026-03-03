import Combine

class MainViewModel : ObservableObject {
    
    @Published private(set) var actualyUser: User? = UserManager.shared.currentUser
    @Published var selectedBank: Bank? = nil
    @Published private(set) var errorMessage: String = ""
    @Published var showErrorAlert: Bool = false
    @Published var menuScreen: MainScreens = .none
    
    func deleteTapped(_ user: User) {
        do {
           try UserManager.shared.deleteUser(user)
        } catch UserListExeption.attemptDeleteAdmin {
            showError("Нельзя удалить администратора")
        } catch {
            print("Unexpected error: \(error)")
        }
    }
    
    func changeAccessTapped(_ user: User) {
        do {
           try UserManager.shared.changeAccess(user)
                    LogManager.shared.logAccessChange(
                        targetUser: user
                    )
            
        } catch UserListExeption.changeAdmin {
            showError("Нельзя изменять администратора")
        } catch UserListExeption.noAccessToChange {
            showError("Нету доступа к изменению")
        } catch {
            print("Unexpected error: \(error)")
        }
    }
    
    func changeRoleTapped(_ user: User, role: Int32) {
        do {
           try UserManager.shared.changeRole(user, role: role)
            if role == UserRole.manager.rawValue && user.isApproved == false {
                try UserManager.shared.changeAccess(user)
            }
        } catch UserListExeption.changeAdmin {
            showError("Нельзя изменять администратора")
        } catch {
            print("Unexpected error: \(error)")
        }
    }
    
    private func showError(_ text: String) {
        self.errorMessage = text
        showErrorAlert = true
    }
    
    func getUserWithoutCompany(users: [User]) -> [User] {
        return users.filter { $0.company == nil && $0.role == UserRole.client.rawValue }
    }
}
