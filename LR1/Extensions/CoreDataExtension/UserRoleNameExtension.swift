extension User {
    var rolName: String {
        switch self.role {
        case 0:
            return "admin"
        case 1:
            return "manager"
        case 2:
            return "user"
        default:
            return "user"
        }
    }
}
