struct RequestRow: View {
    @ObservedObject var request: SalaryRequest
    
    var onClickApprove: () -> Void
    var onClickReject: () -> Void
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                VStack(alignment: .leading) {
                    Text("Сумма: \(request.salary?.description ?? "ErrorSalary")")
                    Text("\(request.date?.formatted(.dateTime) ?? "ErrorDate")")
                    Text("\(request.status?.description ?? "ErrorStatus")")
                }
                
                Spacer()
                
                if request.status == "На рассмотрении" {
                    VStack {
                        Button {
                            onClickApprove()
                        } label: {
                            Text("Одобрить")
                        }
                        Button {
                            onClickReject()
                        } label: {
                            Text("Отклонить")
                        }
                    }
                }
            }
            .padding()
        }
        .listStyle()
    }
}
