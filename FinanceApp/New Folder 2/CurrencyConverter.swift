import Foundation

final class CurrencyConverter {
    
    static func convert(_ amountInRub: Double) -> Double {
        switch Currency.current {
        case .rub:
            return amountInRub
        case .usd:
            return amountInRub / 77.0
        case .eur:
            return amountInRub / 90.0
        }
    }
    
    static func format(_ amountInRub: Double) -> String {
        let converted = convert(amountInRub)
        
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 2
        formatter.locale = Locale(identifier: "ru_RU")
        
        let number = formatter.string(from: NSNumber(value: converted)) ?? "\(converted)"
        
        return "\(number) \(Currency.current.symbol)"
    }
}
