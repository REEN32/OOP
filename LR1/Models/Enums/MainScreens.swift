enum MainScreens {
    case none
    case userList
    case bankList(User)
    case companyList
    case addBack
    case addCompany
    case personalAccount
    case userAccount(User)
    case accountManagement(Account)
    case depositManagement(Deposit)
    case companyUserList
    case slaryRequests(User)
    case logs
}
