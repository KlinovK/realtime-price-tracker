import Foundation
import SwiftData

public enum InputError: Error, Equatable {
    case syntax, scale, range, unrepresentable
}

/// A candidate input policy for the spike, not a production financial type.
public enum DecimalProbe {
    public static let locale = Locale(identifier: "en_US_POSIX")

    public static func parseCandidateQuantity(_ text: String) throws -> Decimal {
        guard text.range(of: #"^[0-9]+(?:\.[0-9]+)?$"#, options: .regularExpression) != nil else {
            throw InputError.syntax
        }
        let parts = text.split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count < 2 || parts[1].count <= 18 else { throw InputError.scale }
        guard let value = Decimal(string: text, locale: locale), !value.isNaN else {
            throw InputError.unrepresentable
        }
        guard value >= Decimal(string: "0.000000000000000001", locale: locale)!,
              value <= Decimal(string: "1000000000000000", locale: locale)! else {
            throw InputError.range
        }
        // Candidate bounds contain at most 34 significant digits. A longer
        // spelling can be accepted by Decimal after silent precision loss.
        let significant = text.filter(\.isNumber).drop(while: { $0 == "0" })
        guard significant.count <= 38 else { throw InputError.unrepresentable }
        return value
    }

    public static func canonical(_ value: Decimal) -> String {
        var copy = value
        return NSDecimalString(&copy, locale)
    }

    public static func calculate(
        _ operation: (UnsafeMutablePointer<Decimal>, UnsafePointer<Decimal>, UnsafePointer<Decimal>, NSDecimalNumber.RoundingMode) -> NSDecimalNumber.CalculationError,
        _ left: Decimal, _ right: Decimal
    ) -> (Decimal, NSDecimalNumber.CalculationError) {
        var lhs = left
        var rhs = right
        var result = Decimal()
        let status = operation(&result, &lhs, &rhs, .bankers)
        return (result, status)
    }

    public static func rounded(_ value: Decimal, scale: Int) -> Decimal {
        var input = value
        var output = Decimal()
        NSDecimalRound(&output, &input, scale, .bankers)
        return output
    }

    public static func chartOnlyDouble(_ value: Decimal) -> Double {
        NSDecimalNumber(decimal: value).doubleValue
    }
}

@Model
public final class DecimalRecord {
    public var key: String
    public var native: Decimal
    public var canonicalText: String

    public init(key: String, native: Decimal) {
        self.key = key
        self.native = native
        canonicalText = DecimalProbe.canonical(native)
    }
}

public func makeFileContainer(at url: URL) throws -> ModelContainer {
    let configuration = ModelConfiguration(
        "SP04", schema: Schema([DecimalRecord.self]),
        url: url, allowsSave: true, cloudKitDatabase: .none
    )
    return try ModelContainer(for: DecimalRecord.self, configurations: configuration)
}
