struct DepositManagment: View {
    @ObservedObject var deposit: Deposit
    @StateObject var bankViewModel: BankViewModel
    
    @State var accoutToTransfer: String = ""
    @State var amount: Decimal?
    @State var stringAmount: String = ""
    @State var confirmationTransferMoney: Bool = false
    
    var onClickCloseAccount: () -> Void
    var onClickBack: () -> Void
    
    var body: some View {
        ZStack {
            VStack(alignment: .leading) {
                HStack {
                    Button {
                        onClickBack()
                    } label: {
                        Text("Назад")
                    }
                    Spacer()
                    HStack {
                        
                        Button(role: .destructive) {
                            onClickCloseAccount()
                        } label: {
                            Text("Закрыть вклад")
                                .foregroundStyle(.red)
                        }
                    }
                }
                HStack {
                    VStack(alignment: .leading) {
                        Text("Баланс: \(deposit.swiftBalance.round().description)")
                            .titleStyle()
                        Text("Процентная ставка: \(deposit.interestRate ?? -1) %")
                        Text("Дата окончания: \(deposit.endDate?.formatted(.dateTime.day().month().year()) ?? "ErrorDate")")
                        Text("\(deposit.number ?? "ErrorNumber")")
                            .foregroundStyle(.secondary)
                    }
                    
                }
                Divider()
                VStack(alignment: .leading) {
                    Text("Перевод")
                        .titleStyle()
                    HStack {
                        VStack {
                            TextField("Введите счёт на который хотитие перевести", text: $accoutToTransfer)
                                .onChange(of: accoutToTransfer) { oldValue, newValue in
                                    let filtered = AccountNumberFormatter.format(for: accoutToTransfer)
                                    accoutToTransfer = filtered
                                }
                            TextField("Введите cумму для перевода", text: $stringAmount)
                                .onChange(of: stringAmount) { oldValue, newValue in
                                    let filtered = DecimalFilter.filterDecimal(for: oldValue,
                                                                               newValue: newValue)
                                    stringAmount = filtered
                                    amount = Decimal(string: stringAmount)
                                }
                        }
                        Button {
                            if !accoutToTransfer.isEmpty, amount != nil {
                                confirmationTransferMoney = true
                            }
                        } label: {
                            Text("Перевести")
                        }
                    }
                }
                VStack(alignment: .leading) {
                    Text("История")
                        .titleStyle()
                    ScrollView {
                        ForEach(deposit.allTransactions, id: \.self) { transaction in
                            TransactionRow(transaction: transaction, account: deposit)
                        }
                    }
                }
            }
            .padding()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(.thinMaterial)
        .clipShape(.rect(cornerRadius: 20))
        .padding()
        .alert("Подтвердите перевод", isPresented: $confirmationTransferMoney) {
            Button {
                bankViewModel.transferMoney(from: deposit, toNumber: accoutToTransfer, amount: amount ?? 0)
            } label: {
                Text("Подтвердить")
            }
            Button(role: .cancel) {
                
            } label: {
                Text("Отменить")
            }
        } message: {
            Text("Сумма перевода: \(amount?.description ?? "-1")\nСчёт получателя: \(accoutToTransfer)")
        }
        .alert("Успешный перевод", isPresented: $bankViewModel.showSuccessAlert) {
            Button("OK") {}
        }
    }
}
