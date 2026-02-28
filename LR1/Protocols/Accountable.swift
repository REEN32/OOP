protocol Accountable: AnyObject {
    var swiftBalance: Decimal { get set }
    var number: String? { get }
    var allTransactions: [Transaction] { get }
    var isBlock: Bool { get set }
}
