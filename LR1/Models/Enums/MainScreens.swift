enum MainScreens {
    case none
    case userList
    case bankList(User)
    case addBack
    case personalAccount
    case userAccount(User)
    case accountManagement(Account)
    case depositManagement(Deposit)
}
