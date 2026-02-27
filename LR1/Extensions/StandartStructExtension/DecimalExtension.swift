extension Decimal {
    func round(count: Int = 2) -> Decimal {
        return DecimalPrintFormatter.round(for: self, count: count)
    }
}
