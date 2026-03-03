struct AccountSelectionRow: View {
    @ObservedObject var account: Account
    
    var body: some View {
        VStack {
            HStack {
                VStack(alignment: .leading) {
                    Text(account.bank?.name ?? "ErrorBank")
                        .font(.caption).bold()
                        .opacity(0.8)
                    Text(account.number ?? "ErrorNumber")
                        .font(.headline)
                }
                Spacer()
                VStack {
                    Text("\(account.swiftBalance.description)")
                        .bold()
                }
            }
            .padding()
        }
        .listStyle()
    }
}
