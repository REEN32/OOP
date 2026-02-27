class DecimalPrintFormatter {
    static func round(for number: Decimal, count: Int) -> Decimal {
        if !number.description.contains(".") {
            return number
        }
        
        let splitedNumber = number.description.split(separator: ".")
        var newFloat: String = ""
        var nextChar: String = ""
        for (index, digit) in splitedNumber[1].enumerated() {
            if index < count {
                newFloat += String(digit)
            } else if index == count {
                nextChar = String(digit)
            }
        }
        if nextChar.isEmpty || Int(nextChar) ?? 0 >= 5 {
            let newIntFloat = (Int(newFloat) ?? 0) + 1
            newFloat = String(newIntFloat)
        }
        let resultNumber = splitedNumber[0] + "." + newFloat
        let result = Decimal(string: resultNumber) ?? 0
        return result
    }
}
