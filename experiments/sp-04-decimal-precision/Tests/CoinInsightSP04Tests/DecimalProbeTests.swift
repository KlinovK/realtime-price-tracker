@testable import CoinInsightSP04
import Foundation
import SwiftData
import XCTest

final class DecimalProbeTests: XCTestCase {
    private let posix = Locale(identifier: "en_US_POSIX")

    private func exact(_ text: String) -> Decimal {
        Decimal(string: text, locale: posix)!
    }

    func testCandidateInputAndConstruction() throws {
        XCTAssertEqual(try DecimalProbe.parseCandidateQuantity("0.000000000000000001"), exact("0.000000000000000001"))
        XCTAssertEqual(try DecimalProbe.parseCandidateQuantity("1000000000000000"), Decimal(1_000_000_000_000_000))
        XCTAssertEqual(DecimalProbe.canonical(exact("1.2300")), "1.23")
        XCTAssertEqual(exact("-2.5"), -Decimal(25) / Decimal(10))
        XCTAssertEqual(exact("1e-18"), exact("0.000000000000000001"))
        XCTAssertNotEqual(Decimal(0.1 + 0.2), exact("0.3"))
        for input in ["0", "-1", "1.2junk", "1,2", "1e-18", "NaN", "", " 1"] {
            XCTAssertThrowsError(try DecimalProbe.parseCandidateQuantity(input), input)
        }
        XCTAssertThrowsError(try DecimalProbe.parseCandidateQuantity("0.0000000000000000001")) {
            XCTAssertEqual($0 as? InputError, .scale)
        }
        XCTAssertThrowsError(try DecimalProbe.parseCandidateQuantity("1000000000000001")) {
            XCTAssertEqual($0 as? InputError, .range)
        }
        // Foundation's permissive parser alone does not enforce the lexical contract.
        XCTAssertNotNil(Decimal(string: "1.2junk", locale: posix))
    }

    func testCheckedArithmeticAndIndependentVectors() {
        let quantity = exact("1.25")
        let quote = exact("12.34")
        let costPrice = exact("13.00")
        let (market, mStatus) = DecimalProbe.calculate(NSDecimalMultiply, quantity, quote)
        let (cost, cStatus) = DecimalProbe.calculate(NSDecimalMultiply, quantity, costPrice)
        let (profit, pStatus) = DecimalProbe.calculate(NSDecimalSubtract, market, cost)
        XCTAssertEqual(mStatus, .noError)
        XCTAssertEqual(cStatus, .noError)
        XCTAssertEqual(pStatus, .noError)
        XCTAssertEqual(market, exact("15.425"))
        XCTAssertEqual(cost, exact("16.25"))
        XCTAssertEqual(profit, exact("-0.825"))
        let (total, aStatus) = DecimalProbe.calculate(NSDecimalAdd, market, exact("0.000000000000000001"))
        XCTAssertEqual(aStatus, .noError)
        XCTAssertEqual(total, exact("15.425000000000000001"))
        let (percent, dStatus) = DecimalProbe.calculate(NSDecimalDivide, profit, cost)
        XCTAssertEqual(dStatus, .noError)
        XCTAssertEqual(DecimalProbe.rounded(percent * 100, scale: 2), exact("-5.08"))
        let (_, zeroStatus) = DecimalProbe.calculate(NSDecimalDivide, Decimal(1), Decimal(0))
        XCTAssertEqual(zeroStatus, .divideByZero)
        let (_, repeatStatus) = DecimalProbe.calculate(NSDecimalDivide, Decimal(1), Decimal(3))
        XCTAssertEqual(repeatStatus, .noError)
        let (allocation, allocationStatus) = DecimalProbe.calculate(NSDecimalDivide, market, exact("30.85"))
        XCTAssertEqual(allocationStatus, .noError)
        XCTAssertEqual(DecimalProbe.rounded(allocation * 100, scale: 2), exact("50"))
    }

    func testBoundsRoundingSerializationAndPresentation() throws {
        let (maximumProduct, status) = DecimalProbe.calculate(
            NSDecimalMultiply, exact("1000000000000000"), exact("1000000000000")
        )
        XCTAssertEqual(status, .noError)
        XCTAssertEqual(maximumProduct, exact("1000000000000000000000000000"))
        let (_, overflow) = DecimalProbe.calculate(NSDecimalMultiply, exact("1e127"), Decimal(10))
        XCTAssertEqual(overflow, .overflow)
        XCTAssertEqual(DecimalProbe.rounded(exact("2.5"), scale: 0), Decimal(2))
        XCTAssertEqual(DecimalProbe.rounded(exact("3.5"), scale: 0), Decimal(4))
        XCTAssertEqual(DecimalProbe.rounded(exact("-2.5"), scale: 0), Decimal(-2))
        XCTAssertEqual(DecimalProbe.rounded(exact("-3.5"), scale: 0), Decimal(-4))
        let value = exact("0.000000000000000001")
        let encoded = try JSONEncoder().encode(value)
        XCTAssertEqual(try JSONDecoder().decode(Decimal.self, from: encoded), value)
        let large = exact("999999999999999.999999999999999999")
        XCTAssertEqual(try JSONDecoder().decode(Decimal.self, from: JSONEncoder().encode(large)), large)
        let stringData = try JSONEncoder().encode(DecimalProbe.canonical(value))
        XCTAssertEqual(try JSONDecoder().decode(String.self, from: stringData), "0.000000000000000001")
        let us = NumberFormatter()
        us.locale = Locale(identifier: "en_US")
        us.numberStyle = .decimal
        let de = NumberFormatter()
        de.locale = Locale(identifier: "de_DE")
        de.numberStyle = .decimal
        XCTAssertEqual(us.number(from: "1,234.50")?.decimalValue, exact("1234.5"))
        XCTAssertEqual(de.number(from: "1.234,50")?.decimalValue, exact("1234.5"))
        us.maximumFractionDigits = 2
        XCTAssertEqual(us.string(from: NSDecimalNumber(decimal: value)), "0")
        XCTAssertEqual(value, exact("0.000000000000000001"))
        XCTAssertEqual(DecimalProbe.chartOnlyDouble(value), 1e-18)
    }

    func testErrorStatusProbes() {
        let (mixed, mixedStatus) = DecimalProbe.calculate(NSDecimalAdd, exact("1e30"), exact("1e-18"))
        let (tiny, tinyStatus) = DecimalProbe.calculate(NSDecimalDivide, exact("1e-127"), Decimal(100))
        let (third, thirdStatus) = DecimalProbe.calculate(NSDecimalDivide, Decimal(1), Decimal(3))
        XCTAssertEqual(mixedStatus, .lossOfPrecision)
        XCTAssertEqual(mixed, exact("1e30"))
        XCTAssertEqual(tinyStatus, .underflow)
        XCTAssertTrue(tiny.isNaN)
        XCTAssertEqual(thirdStatus, .noError)
        XCTAssertEqual(DecimalProbe.canonical(third), "0.33333333333333333333333333333333333333")
    }

    @MainActor func testFileBackedNativeAndStringRoundTrip() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appendingPathComponent("sp04.sqlite")
        let values = ["0.000000000000000001", "1000000000000000", "-0.123456789012345678", "999999999999999.999999999999999999"]
        for cycle in 0..<3 {
            let container = try makeFileContainer(at: url)
            let context = ModelContext(container)
            if cycle == 0 {
                for (index, value) in values.enumerated() {
                    context.insert(DecimalRecord(key: String(index), native: exact(value)))
                }
                try context.save()
            }
            let fresh = ModelContext(container)
            let records = try fresh.fetch(FetchDescriptor<DecimalRecord>())
            XCTAssertEqual(records.count, values.count)
            for record in records {
                let expected = exact(values[Int(record.key)!])
                if record.key == "2" {
                    XCTAssertEqual(record.native, exact("-0.123456789012346"))
                    XCTAssertNotEqual(record.native, expected)
                } else if record.key == "3" {
                    XCTAssertEqual(record.native, exact("1000000000000000"))
                    XCTAssertNotEqual(record.native, expected)
                } else {
                    XCTAssertEqual(record.native, expected)
                }
                XCTAssertEqual(Decimal(string: record.canonicalText, locale: posix), expected)
                if record.key == "3" {
                    XCTAssertNotEqual(DecimalProbe.canonical(record.native), record.canonicalText)
                }
            }
            if cycle > 0 {
                let tiny = try XCTUnwrap(records.first(where: { $0.key == "0" }))
                tiny.canonicalText = DecimalProbe.canonical(exact(values[0]))
                try fresh.save()
            }
        }
    }
}
