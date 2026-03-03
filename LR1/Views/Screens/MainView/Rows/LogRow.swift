struct LogRow: View {
    @ObservedObject var log: ActionLog
    var vm: LogViewModel = LogViewModel()
    
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                VStack(alignment: .leading) {
                    Text(log.actionType ?? "ErrorType")
                    Text(log.details ?? "ErrorDetails")
                    if let amount = log.amount, amount != 0 {
                        Text("Cумма: \(amount.description)")
                    }
                    Text(log.date?.formatted(date: .abbreviated, time: .shortened) ?? "ErrorDate")
                }
                
                Spacer()
                
                VStack {
                    switch log.actionType {
                    case "MoneyTransfer":
                        logButton(log: log, onClick: vm.undoTransfer)
                    case "ChangeAccess":
                        logButton(log: log, onClick: vm.undoAccessChange)
                    case "AccountBlockChange":
                        logButton(log: log, onClick: vm.undoAccountBlock)
                    case "SalaryRequestCreate":
                        logButton(log: log, onClick: vm.undoSalaryRequest)
                    case "AddEmployee":
                        logButton(log: log, onClick: vm.undoAddEmployee)
                    case "DeleteEmployee":
                        logButton(log: log, onClick: vm.undoDeleteEmployee)
                    default:
                        EmptyView()
                    }
                }
            }
            .padding()
        }
        .listStyle()
    }
    
    @ViewBuilder
    private func logButton(log: ActionLog, onClick: @escaping (ActionLog) -> Void ) -> some View {
        Button {
            onClick(log)
        } label: {
            Text("Отменить")
        }
    }
}
