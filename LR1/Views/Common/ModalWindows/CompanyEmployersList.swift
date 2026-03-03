struct CompanyEmployeesList: View {
    @ObservedObject var company: Company
    var onDelete: (User) -> Void
    var onSalaryRequest: (User) -> Void

    var body: some View {
        let employers = CompanyManager.shared.getCompanyEmployers(company: company)

        VStack {
            ForEach(employers, id: \.objectID) { employer in
                CompanyUserRow(employer: employer, onClickDelete: {
                    onDelete(employer)
                }, onCLickSalaryRequest: {
                    onSalaryRequest(employer)
                })
            }
        }
    }
}
