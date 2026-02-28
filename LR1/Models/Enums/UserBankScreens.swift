enum UserBankScreens: Equatable {
    case none
    case account
    case deposit
    case accountHistory(Account)
    case depositHistory(Deposit)
}
