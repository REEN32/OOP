class DecimalFilter {
    static func filterDecimal(for currentStr: String, newValue: String) -> String {
        guard currentStr.count < newValue.count else { return newValue }
        
        let newCharRaw = String(newValue.last ?? "0")
        let newChar = newCharRaw.replacingOccurrences(of: ",", with: ".")
        let haveComma = currentStr.contains(".")
        
        if newChar == "." {
            if !haveComma && !currentStr.isEmpty {
                return currentStr + "."
            } else {
                return currentStr
            }
        }
        
        if "0123456789".contains(newChar) {
            if haveComma {
                let parts = currentStr.components(separatedBy: ".")
                if parts.count > 1 && parts[1].count < 2 {
                    return currentStr + newChar
                } else {
                    return currentStr
                }
            } else {
                return currentStr + newChar
            }
        }
        return currentStr
    }
}
