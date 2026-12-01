// SPDX-License-Identifier: Apache-2.0

import Foundation
import XCTest
@testable import ProbeKit

final class JSONValueTests: XCTestCase {
    func testNumbersAreWrittenRoundedToSixDecimalPlaces() {
        let cases: [(Double, String)] = [
            (0, "0.0"), (-0.0, "0.0"), (1, "1.0"), (-1, "-1.0"), (0.1 + 0.2, "0.3"),
            (1.0000004, "1.0"), (1.0000006, "1.000001"), (-1.0000006, "-1.000001"),
            (0.0000004, "0.0"), (-0.0000004, "0.0"), (0.00000051, "0.000001"), (-0.00000051, "-0.000001"),
            (0.000001, "0.000001"), (1e-7, "0.0"), (5e-324, "0.0"), (-5e-324, "0.0"),
            (1.9999999, "2.0"), (-1.9999999, "-2.0"), (0.9999996, "1.0"),
            (123456.789, "123456.789"), (3.14159265358979, "3.141593"), (2.5, "2.5"), (100, "100.0"),
            (0.05, "0.05"), (10.000001, "10.000001"), (1e15 + 0.5, "1000000000000000.5"),
            (9007199254740992, "9007199254740992.0"), (1e300, "1e+300"), (-1e300, "-1e+300"),
            (Double(Float(0.1)), "0.1"),
            (.nan, "\"NaN\""), (.infinity, "\"+Infinity\""), (-.infinity, "\"-Infinity\""),
        ]
        for (value, expected) in cases {
            XCTAssertEqual(JSONValue.number(value).serialized(), expected, "for \(value)")
        }
    }

    func testRounded6() {
        XCTAssertEqual(JSONValue.rounded6(3.14159265358979), 3.141593)
        XCTAssertEqual(JSONValue.rounded6(-1.0000006), -1.000001)
        XCTAssertEqual(JSONValue.rounded6(1e300), 1e300)
        XCTAssertTrue(JSONValue.rounded6(.nan).isNaN)
        XCTAssertEqual(JSONValue.rounded6(-0.0000004).sign, .plus)
        // Decided on the exact value, like the text: these doubles lie just below and exactly on a half.
        XCTAssertEqual(JSONValue.rounded6(0.1234565), 0.123456)
        XCTAssertEqual(JSONValue.rounded6(0.0078125), 0.007813)
        XCTAssertEqual(JSONValue.rounded6(-0.0078125), -0.007813)
        XCTAssertEqual(JSONValue.rounded6(.infinity), .infinity)
        XCTAssertEqual(JSONValue.rounded6(-.infinity), -.infinity)
        XCTAssertEqual(JSONValue.rounded6(9007199254740992), 9007199254740992)
        XCTAssertEqual(JSONValue.rounded6(.greatestFiniteMagnitude), .greatestFiniteMagnitude)
        XCTAssertEqual(JSONValue.rounded6(5e-324), 0)
    }

    /// Over many magnitudes: the text is a plain decimal with at most 6 fractional digits, and it
    /// is within half a millionth of the value.
    func testRoundingPropertyOverGeneratedValues() throws {
        var state: UInt64 = 0x9E37_79B9_7F4A_7C15
        func next() -> UInt64 {
            state = state &* 6364136223846793005 &+ 1442695040888963407
            return state >> 11
        }
        for index in 0..<20000 {
            let unit = Double(next()) / Double(1 << 53)
            let exponent = Double(next() % 23) - 9
            let value = (index % 2 == 0 ? 1 : -1) * unit * pow(10, exponent)
            let text = JSONValue.number(value).serialized()
            let digits = text.drop { $0 == "-" }
            let parts = digits.split(separator: ".", omittingEmptySubsequences: false)
            XCTAssertEqual(parts.count, 2, text)
            guard parts.count == 2 else { continue }
            XCTAssertTrue(!parts[0].isEmpty && parts[0].allSatisfy { $0.isASCII && $0.isNumber }, text)
            XCTAssertTrue((1...6).contains(parts[1].count) && parts[1].allSatisfy { $0.isASCII && $0.isNumber }, text)
            XCTAssertFalse(parts[0].count > 1 && parts[0].hasPrefix("0"), text)
            let parsed = try XCTUnwrap(Double(text), text)
            XCTAssertLessThanOrEqual(abs(parsed - value), 0.5000001e-6 + value.ulp, "\(value) was written as \(text)")
            XCTAssertEqual(JSONValue.rounded6(value), parsed, "for \(value)")
        }
    }

    /// The rounding is of the value the double holds, half away from zero, and not of a product
    /// that was itself rounded.
    func testRoundingDecidesOnTheExactValue() {
        let cases: [(Double, String)] = [
            (0.1234565, "0.123456"),  // the double is just below the half
            (0.0000005, "0.0"),  // likewise
            (0.0078125, "0.007813"), (-0.0078125, "-0.007813"),  // 7812.5 millionths exactly
            (0.0234375, "0.023438"), (1.5078125, "1.507813"),
        ]
        for (value, expected) in cases {
            XCTAssertEqual(JSONValue.number(value).serialized(), expected, "for \(value)")
        }
    }

    /// `value`, which is normal, positive, and below 2^40, in millionths rounded half up, computed
    /// with integers only.
    private func exactMillionths(_ value: Double) -> UInt64 {
        let significand = value.significandBitPattern | (UInt64(1) << 52)
        let exponent = Int(value.exponent) - 52
        if exponent >= 0 {
            return (significand << UInt64(exponent)) * 1_000_000
        }
        let shift = -exponent
        let product = significand.multipliedFullWidth(by: 1_000_000)
        if shift >= 128 { return 0 }
        let quotient: UInt64
        let roundsUp: Bool
        if shift < 64 {
            let count = UInt64(shift)
            quotient = (product.high << (64 - count)) | (product.low >> count)
            roundsUp = (product.low & ((UInt64(1) << count) - 1)) >= (UInt64(1) << (count - 1))
        } else if shift == 64 {
            quotient = product.high
            roundsUp = product.low >= (UInt64(1) << 63)
        } else {
            let count = UInt64(shift - 64)
            quotient = product.high >> count
            roundsUp = (product.high & ((UInt64(1) << count) - 1)) >= (UInt64(1) << (count - 1))
        }
        return quotient + (roundsUp ? 1 : 0)
    }

    func testRoundingAgreesWithIntegerArithmetic() throws {
        var state: UInt64 = 0x9E37_79B9_7F4A_7C15
        func next() -> UInt64 {
            state = state &* 6364136223846793005 &+ 1442695040888963407
            return state >> 11
        }
        var values: [Double] = [0.1234565, 0.0000005, 0.0078125, 0.9999995, 0.9999996, 1e-9, 1099511627775.9999]
        for _ in 0..<10000 {
            // Doubles next to a half-millionth, where a rounded product decides wrongly.
            values.append((Double(next() % 2_000_000_000) + 0.5) / 1_000_000)
            // Doubles of many magnitudes.
            values.append(Double(next()) / Double(1 << 53) * pow(10, Double(next() % 18) - 8))
        }
        var checked = 0
        for value in values where value.isNormal && value < 1_099_511_627_776 {
            checked += 1
            let expected = exactMillionths(value)
            for signed in [value, -value] {
                let parts = try XCTUnwrap(JSONValue.decimalParts(signed), "\(signed)")
                XCTAssertEqual(parts.whole * 1_000_000 + parts.millionths, expected, "for \(signed)")
                XCTAssertLessThan(parts.millionths, 1_000_000, "for \(signed)")
                XCTAssertEqual(parts.negative, signed < 0 && expected != 0, "for \(signed)")
            }
        }
        XCTAssertEqual(checked, values.count, "a generated value fell outside the range this test covers")
        XCTAssertEqual(values.count, 20007)
    }

    /// Over many magnitudes: the text is a plain decimal with one to six fractional digits.
    func testNumberTextIsAPlainDecimal() throws {
        var state: UInt64 = 0x1234_5678_9ABC_DEF1
        func next() -> UInt64 {
            state = state &* 6364136223846793005 &+ 1442695040888963407
            return state >> 11
        }
        for index in 0..<5000 {
            let unit = Double(next()) / Double(1 << 53)
            let value = (index % 2 == 0 ? 1 : -1) * unit * pow(10, Double(next() % 23) - 9)
            let text = JSONValue.number(value).serialized()
            let digits = text.drop { $0 == "-" }
            let parts = digits.split(separator: ".", omittingEmptySubsequences: false)
            XCTAssertEqual(parts.count, 2, text)
            guard parts.count == 2 else { continue }
            XCTAssertTrue(!parts[0].isEmpty && parts[0].allSatisfy { "0123456789".contains($0) }, text)
            XCTAssertTrue((1...6).contains(parts[1].count) && parts[1].allSatisfy { "0123456789".contains($0) }, text)
            XCTAssertFalse(parts[0].count > 1 && parts[0].hasPrefix("0"), text)
            XCTAssertFalse(parts[1].count > 1 && parts[1].hasSuffix("0"), text)
            XCTAssertFalse(text == "-0.0", "\(value)")
        }
    }

    func testNumbersWithoutAFractionalPartKeepTheirValue() throws {
        let cases: [(Double, String)] = [
            (2251799813685248.5, "2251799813685248.5"),
            (4503599627370496, "4503599627370496.0"), (4503599627370497, "4503599627370497.0"),
            (9007199254740991, "9007199254740991.0"),
            (9007199254740992, "9007199254740992.0"), (-9007199254740992, "-9007199254740992.0"),
            (1e16, "1e+16"), (1e300, "1e+300"), (-1e300, "-1e+300"),
            (.greatestFiniteMagnitude, "1.7976931348623157e+308"),
        ]
        for (value, expected) in cases {
            let text = JSONValue.number(value).serialized()
            XCTAssertEqual(text, expected, "for \(value)")
            let parsed = try JSONSerialization.jsonObject(with: Data("[\(text)]".utf8)) as? [Any]
            XCTAssertEqual(parsed?.map { jsonNumber($0) }, [value])
        }
        // The largest number with a fractional part. Its 17 digits are read back with the standard
        // library: Foundation's JSON reader on Linux returns the neighbouring whole number.
        let largest = JSONValue.number(4503599627370495.5).serialized()
        XCTAssertEqual(largest, "4503599627370495.5")
        XCTAssertEqual(Double(largest), 4503599627370495.5)
        // Foundation's reader still takes it for a number, and for no other than a neighbour.
        let read = try JSONSerialization.jsonObject(with: Data("[\(largest)]".utf8)) as? [Any]
        XCTAssertEqual(read?.count, 1)
        let neighbour = try XCTUnwrap(jsonNumber(read?.first))
        XCTAssertLessThanOrEqual(abs(neighbour - 4503599627370495.5), 0.5)
    }

    /// JSON has no non-finite numbers. They are written as the strings that the comparator's
    /// contract names for them (tools/comparator/README.md, "Documents"), and never as the
    /// literals `NaN` and `Infinity`, which make a document unreadable.
    func testNonFiniteNumbers() throws {
        XCTAssertEqual(JSONValue.number(.nan).serialized(), "\"NaN\"")
        XCTAssertEqual(JSONValue.number(-.nan).serialized(), "\"NaN\"")
        XCTAssertEqual(JSONValue.number(.signalingNaN).serialized(), "\"NaN\"")
        XCTAssertEqual(JSONValue.number(.infinity).serialized(), "\"+Infinity\"")
        XCTAssertEqual(JSONValue.number(-.infinity).serialized(), "\"-Infinity\"")
        XCTAssertEqual(try JSONValue.converting(Float.infinity).serialized(), "\"+Infinity\"")
        XCTAssertEqual(try JSONValue.converting(-Float.infinity).serialized(), "\"-Infinity\"")
        XCTAssertEqual(try JSONValue.converting(CGFloat.nan).serialized(), "\"NaN\"")
        XCTAssertEqual(try JSONValue.converting(NSNumber(value: Double.nan)).serialized(), "\"NaN\"")

        for pretty in [false, true] {
            let text = JSONValue.object(["n": .array([.number(.nan), .number(-.infinity), .number(1)])]).serialized(pretty: pretty)
            let parsed = try JSONSerialization.jsonObject(with: Data(text.utf8)) as? [String: [Any]]
            XCTAssertEqual(parsed?["n"]?[0] as? String, "NaN", text)
            XCTAssertEqual(parsed?["n"]?[1] as? String, "-Infinity", text)
            XCTAssertEqual(parsed?["n"]?.count, 3, text)
        }
        XCTAssertEqual(JSONValue.array([.number(.nan), .number(1)]).serialized(pretty: true), "[\"NaN\", 1.0]")
    }

    /// What the comparator's contract says of the numbers ProbeKit writes (tools/comparator/README.md,
    /// "Documents"): an integer has no fractional part and no exponent; a floating-point number
    /// has one or the other, so the two never read as the same type; no number is spelled with
    /// more than 64 characters or with an exponent beyond 400.
    func testNumbersAreSpelledAsTheComparatorContractRequires() throws {
        let integers: [JSONValue] = [.integer(0), .integer(-1), .integer(.min), .integer(.max), .unsignedInteger(.max)]
        for value in integers {
            let text = value.serialized()
            XCTAssertTrue(text.allSatisfy { "-0123456789".contains($0) }, text)
            XCTAssertLessThanOrEqual(text.count, 64, text)
        }
        let doubles: [Double] = [
            0, -0.0, 1, -1, 0.5, 1e-7, 5e-324, 2.2250738585072014e-308, 123456.789, 9007199254740991, 9007199254740992,
            1e16, 1e17, 1.5e17, 1e21, 1e22, 1e100, 1e300, -1e300, .greatestFiniteMagnitude, -.greatestFiniteMagnitude,
        ]
        var exponents: [Int] = []
        for value in doubles {
            let text = JSONValue.number(value).serialized()
            XCTAssertTrue(text.contains(".") || text.contains("e"), "\(text) would be read as an integer")
            XCTAssertTrue(text.allSatisfy { "-+.e0123456789".contains($0) }, text)
            XCTAssertLessThanOrEqual(text.count, 64, text)
            if let mark = text.firstIndex(of: "e") {
                let exponent = try XCTUnwrap(Int(text[text.index(after: mark)...]), text)
                XCTAssertLessThanOrEqual(abs(exponent), 400, text)
                exponents.append(exponent)
            }
            let parsed = try JSONSerialization.jsonObject(with: Data("[\(text)]".utf8)) as? [Any]
            XCTAssertEqual(parsed?.count, 1, text)
            if value.magnitude < 9007199254740992 {
                XCTAssertEqual(jsonNumber(parsed?.first), JSONValue.rounded6(value), text)
            } else {
                XCTAssertEqual(jsonNumber(parsed?.first), value, text)
            }
        }
        // The values of 1e16 and above are the ones written with an exponent, so the limit was tried.
        XCTAssertEqual(exponents, [16, 17, 17, 21, 22, 100, 300, 300, 308, 308])
    }

    func testScalarsAndTypeDistinction() {
        XCTAssertEqual(JSONValue.null.serialized(), "null")
        XCTAssertEqual(JSONValue.bool(true).serialized(), "true")
        XCTAssertEqual(JSONValue.bool(false).serialized(), "false")
        XCTAssertEqual(JSONValue.integer(1).serialized(), "1")
        XCTAssertEqual(JSONValue.number(1).serialized(), "1.0")
        XCTAssertEqual(JSONValue.integer(.min).serialized(), "-9223372036854775808")
        XCTAssertEqual(JSONValue.integer(.max).serialized(), "9223372036854775807")
        XCTAssertEqual(JSONValue.unsignedInteger(.max).serialized(), "18446744073709551615")
    }

    func testStringEscaping() throws {
        let raw = "a\"b\\c\n\r\t\u{0}\u{1F}\u{7F}/é日本\u{1F600}\u{2028}"
        let text = JSONValue.string(raw).serialized()
        XCTAssertEqual(text, "\"a\\\"b\\\\c\\n\\r\\t\\u0000\\u001f\\u007f/é日本\u{1F600}\u{2028}\"")
        let parsed = try JSONSerialization.jsonObject(with: Data("[\(text)]".utf8)) as? [String]
        XCTAssertEqual(parsed, [raw])
    }

    func testCompactFormSortsKeysByUTF8Bytes() {
        let value = JSONValue.object(["a": .integer(1), "B": .array([]), "é": .null, "z": .object([:]), "aa": .array([.bool(true), .number(0.5)])])
        XCTAssertEqual(value.serialized(), "{\"B\":[],\"a\":1,\"aa\":[true,0.5],\"z\":{},\"é\":null}")
    }

    func testPrettyForm() throws {
        let value = JSONValue.object([
            "values": .array([.integer(2), .integer(4), .integer(6)]),
            "nested": .array([.object(["k": .string("v")]), .array([.number(1), .number(2)]), .array([])]),
            "empty": .object([:]),
        ])
        let expected = """
            {
              "empty": {},
              "nested": [
                {
                  "k": "v"
                },
                [1.0, 2.0],
                []
              ],
              "values": [2, 4, 6]
            }
            """
        XCTAssertEqual(value.serialized(pretty: true), expected)
        let pretty = try JSONSerialization.jsonObject(with: Data(value.serialized(pretty: true).utf8)) as? NSDictionary
        let compact = try JSONSerialization.jsonObject(with: Data(value.serialized().utf8)) as? NSDictionary
        XCTAssertNotNil(pretty)
        XCTAssertEqual(pretty, compact)
    }

    func testConversionOfSwiftValues() throws {
        XCTAssertEqual(try JSONValue.converting(nil), .null)
        XCTAssertEqual(try JSONValue.converting(true), .bool(true))
        XCTAssertEqual(try JSONValue.converting(1), .integer(1))
        XCTAssertEqual(try JSONValue.converting(1.0), .number(1))
        XCTAssertEqual(try JSONValue.converting(Float(0.5)), .number(0.5))
        XCTAssertEqual(try JSONValue.converting(CGFloat(0.25)), .number(0.25))
        XCTAssertEqual(try JSONValue.converting("s"), .string("s"))
        XCTAssertEqual(try JSONValue.converting("abc".dropFirst()), .string("bc"))
        XCTAssertEqual(try JSONValue.converting(Character("x")), .string("x"))
        XCTAssertEqual(try JSONValue.converting(Int8(-8)), .integer(-8))
        XCTAssertEqual(try JSONValue.converting(Int16(-16)), .integer(-16))
        XCTAssertEqual(try JSONValue.converting(Int32(-32)), .integer(-32))
        XCTAssertEqual(try JSONValue.converting(Int64.min), .integer(.min))
        XCTAssertEqual(try JSONValue.converting(UInt8(8)), .integer(8))
        XCTAssertEqual(try JSONValue.converting(UInt16(16)), .integer(16))
        XCTAssertEqual(try JSONValue.converting(UInt32.max), .integer(4294967295))
        XCTAssertEqual(try JSONValue.converting(UInt(7)), .integer(7))
        XCTAssertEqual(try JSONValue.converting(UInt64(Int64.max)), .integer(.max))
        XCTAssertEqual(try JSONValue.converting(UInt64(Int64.max) + 1), .unsignedInteger(9223372036854775808))
        XCTAssertEqual(try JSONValue.converting(UInt64.max), .unsignedInteger(.max))
        XCTAssertEqual(try JSONValue.converting(JSONValue.array([.null])), .array([.null]))
        let made = JSONValue.object(["a": .array([.number(0.5), .integer(1)]), "s": .string("x")])
        XCTAssertEqual(try JSONValue.converting(made), made)
        XCTAssertEqual(try JSONValue.converting([made, made]), .array([made, made]))
        XCTAssertEqual(try JSONValue.converting(CGPoint(x: 1, y: 2)), .array([.number(1), .number(2)]))
        XCTAssertEqual(try JSONValue.converting(CGSize(width: 3, height: 4)), .array([.number(3), .number(4)]))
        XCTAssertEqual(try JSONValue.converting(CGRect(x: 1, y: 2, width: 3, height: 4)), .array([.number(1), .number(2), .number(3), .number(4)]))
    }

    func testConversionOfOptionalsAndCollections() throws {
        let some: Int? = 5
        let none: Int? = nil
        let nested: Int?? = .some(nil)
        XCTAssertEqual(try JSONValue.converting(some), .integer(5))
        XCTAssertEqual(try JSONValue.converting(none), .null)
        XCTAssertEqual(try JSONValue.converting(nested as Any), .null)
        XCTAssertEqual(try JSONValue.converting(some as Any), .integer(5))
        XCTAssertEqual(try JSONValue.converting([1, 2, 3]), .array([.integer(1), .integer(2), .integer(3)]))
        XCTAssertEqual(try JSONValue.converting([Int]()), .array([]))
        XCTAssertEqual(try JSONValue.converting([1, nil, 3] as [Int?]), .array([.integer(1), .null, .integer(3)]))
        XCTAssertEqual(try JSONValue.converting([1.5, 2][...]), .array([.number(1.5), .number(2)]))
        XCTAssertEqual(try JSONValue.converting(ContiguousArray(["a"])), .array([.string("a")]))
        XCTAssertEqual(try JSONValue.converting(["k": [true, false]]), .object(["k": .array([.bool(true), .bool(false)])]))
        XCTAssertEqual(try JSONValue.converting([String: Int]()), .object([:]))
        let mixed: [String: Any] = ["i": 1, "d": 1.0, "s": "x", "b": false, "n": none as Any, "a": [["x": 1]] as [Any]]
        XCTAssertEqual(try JSONValue.converting(mixed), .object([
            "i": .integer(1), "d": .number(1), "s": .string("x"), "b": .bool(false), "n": .null,
            "a": .array([.object(["x": .integer(1)])]),
        ]))
    }

    func testConversionOfFoundationObjects() throws {
        XCTAssertEqual(try JSONValue.converting(NSNull()), .null)
        XCTAssertEqual(try JSONValue.converting(NSNumber(value: true)), .bool(true))
        XCTAssertEqual(try JSONValue.converting(NSNumber(value: false)), .bool(false))
        XCTAssertEqual(try JSONValue.converting(NSNumber(value: 1)), .integer(1))
        XCTAssertEqual(try JSONValue.converting(NSNumber(value: 0)), .integer(0))
        XCTAssertEqual(try JSONValue.converting(NSNumber(value: Int8(1))), .integer(1))
        XCTAssertEqual(try JSONValue.converting(NSNumber(value: -5)), .integer(-5))
        XCTAssertEqual(try JSONValue.converting(NSNumber(value: 1.0)), .number(1))
        XCTAssertEqual(try JSONValue.converting(NSNumber(value: Float(0.5))), .number(0.5))
        XCTAssertEqual(try JSONValue.converting(NSNumber(value: UInt64.max)), .unsignedInteger(.max))
        XCTAssertEqual(try JSONValue.converting(NSString(string: "ns")), .string("ns"))
        let array = NSArray(array: [NSNumber(value: 1), NSString(string: "two"), NSNull(), NSNumber(value: true)])
        XCTAssertEqual(try JSONValue.converting(array), .array([.integer(1), .string("two"), .null, .bool(true)]))
        let dictionary = NSDictionary(dictionary: [NSString(string: "k"): NSNumber(value: 2.5)])
        XCTAssertEqual(try JSONValue.converting(dictionary), .object(["k": .number(2.5)]))
        XCTAssertThrowsError(try JSONValue.converting(NSDictionary(dictionary: [NSNumber(value: 1): NSNumber(value: 2)])))
        XCTAssertThrowsError(try JSONValue.converting(NSObject()))
    }

    /// A Foundation object inside an optional keeps the kind it has outside one: a number object
    /// holding 1 stays an integer and one holding 2.0 stays a number, on every platform.
    func testConversionOfOptionalFoundationObjects() throws {
        let one: NSNumber? = NSNumber(value: 1)
        let zero: NSNumber?? = NSNumber(value: 0)
        let two: NSNumber? = NSNumber(value: 2.0)
        let yes: NSNumber? = NSNumber(value: true)
        let absent: NSNumber? = nil
        XCTAssertEqual(try JSONValue.converting(one as Any), .integer(1))
        XCTAssertEqual(try JSONValue.converting(zero as Any), .integer(0))
        XCTAssertEqual(try JSONValue.converting(two as Any), .number(2))
        XCTAssertEqual(try JSONValue.converting(yes as Any), .bool(true))
        XCTAssertEqual(try JSONValue.converting(absent as Any), .null)
        let numbers: [NSNumber?] = [NSNumber(value: 1), NSNumber(value: 2.0), nil, NSNumber(value: false)]
        XCTAssertEqual(try JSONValue.converting(numbers), .array([.integer(1), .number(2), .null, .bool(false)]))
        XCTAssertEqual(try JSONValue.converting(numbers).serialized(), "[1,2.0,null,false]")
        let anys: [Any?] = [NSNumber(value: 1), NSNumber(value: 2.0), NSString(string: "s"), NSNull(), nil]
        XCTAssertEqual(try JSONValue.converting(anys), .array([.integer(1), .number(2), .string("s"), .null, .null]))
        let members: [String: NSNumber?] = ["i": NSNumber(value: 1), "d": NSNumber(value: 2.0), "n": nil]
        XCTAssertEqual(try JSONValue.converting(members), .object(["i": .integer(1), "d": .number(2), "n": .null]))
        let array: NSArray? = NSArray(array: [NSNumber(value: 1)])
        XCTAssertEqual(try JSONValue.converting(array as Any), .array([.integer(1)]))
    }

    func testConversionRejectsWhatIsNotJSON() {
        struct Custom {}
        enum Choice { case a }
        func failure(_ value: Any?) -> JSONConversionError? {
            var caught: JSONConversionError?
            XCTAssertThrowsError(try JSONValue.converting(value)) { caught = $0 as? JSONConversionError }
            return caught
        }
        let closure: () -> Int = { 1 }
        XCTAssertEqual(failure(Custom())?.path, "$")
        XCTAssertNotNil(failure(Choice.a))
        XCTAssertNotNil(failure((1, 2)))
        XCTAssertNotNil(failure(Set([1])))
        XCTAssertNotNil(failure([1: "a"]))
        XCTAssertNotNil(failure(Date(timeIntervalSinceReferenceDate: 0)))
        XCTAssertNotNil(failure(closure))
        XCTAssertNotNil(failure(1...3))
        XCTAssertEqual(failure(["a": [1, Custom()] as [Any]])?.path, "$.a[1]")
        XCTAssertEqual(failure([[0], [Custom()]] as [[Any]])?.path, "$[1][0]")
        XCTAssertTrue(failure(Custom())?.description.contains("Custom") ?? false)
        XCTAssertTrue(failure(Set([1]))?.description.contains("no defined order") ?? false)
    }

    /// A key stated twice is an error and never a silent choice of one of the values. No standard
    /// dictionary can state one twice, so the case is made with a type that reflects as one.
    func testAKeyStatedTwiceIsRejected() {
        struct Pairs: CustomReflectable {
            var pairs: [(String, Int)]
            var customMirror: Mirror { Mirror(self, unlabeledChildren: pairs, displayStyle: .dictionary) }
        }
        XCTAssertEqual(
            try JSONValue.converting(Pairs(pairs: [("a", 1), ("b", 2)])), .object(["a": .integer(1), "b": .integer(2)]))
        for pairs in [[("a", 1), ("b", 2), ("a", 3)], [("a", 1), ("a", 1)], [("b", 2), ("a", 1), ("c", 3), ("a", 1)]] {
            assertFails("the key \"a\" occurs twice") {
                _ = try JSONValue.converting(Pairs(pairs: pairs))
            }
        }
        XCTAssertEqual(
            try JSONValue.converting(["o": Pairs(pairs: [("a", 1), ("b", 2)])]),
            .object(["o": .object(["a": .integer(1), "b": .integer(2)])]))
        assertFails("the key \"b\" occurs twice") {
            _ = try JSONValue.converting(["o": Pairs(pairs: [("a", 1), ("b", 2), ("b", 2)])])
        }
    }

    /// `KeyValuePairs` does not reflect as a dictionary and is refused as any other type is,
    /// whether or not it states a key twice.
    func testKeyValuePairsAreRefused() {
        let repeated: KeyValuePairs<String, Int> = ["a": 1, "b": 2, "a": 3]
        let distinct: KeyValuePairs<String, Int> = ["a": 1, "b": 2]
        for pairs in [repeated, distinct] {
            assertFails("the value at $, of type KeyValuePairs<String, Int>, cannot be made into JSON") {
                _ = try JSONValue.converting(pairs)
            }
        }
    }

    /// `levels` arrays inside one another around `innermost`, which is itself an array or stands
    /// for one, so the value has `levels + 1` levels.
    private func arrays(_ levels: Int, around innermost: Any) -> Any {
        var value = innermost
        for _ in 0..<levels {
            value = [value]
        }
        return value
    }

    func testNestingIsLimited() throws {
        let limit = JSONValue.maximumDepth
        XCTAssertNoThrow(try JSONValue.converting(arrays(limit - 1, around: [1])))
        assertFails("nested more than 64 levels deep") {
            _ = try JSONValue.converting(self.arrays(limit, around: [1]))
        }
        var dictionary: Any = 1
        for _ in 0..<(limit + 1) {
            dictionary = ["k": dictionary]
        }
        assertFails("nested more than 64 levels deep") {
            _ = try JSONValue.converting(dictionary)
        }
    }

    /// The limit counts the containers, so what the innermost one holds makes no difference:
    /// nothing, only nil, or a number.
    func testNestingIsLimitedWhateverTheInnermostContainerHolds() throws {
        let limit = JSONValue.maximumDepth
        let nothing: Int? = nil
        var objects: Any = NSArray()
        var objectsAtTheLimit: Any = NSArray()
        var dictionaries: Any = [String: Int]()
        var dictionariesAtTheLimit: Any = [String: Int]()
        for level in 0..<limit {
            objects = NSArray(array: [objects])
            dictionaries = ["k": dictionaries]
            if level < limit - 1 {
                objectsAtTheLimit = NSArray(array: [objectsAtTheLimit])
                dictionariesAtTheLimit = ["k": dictionariesAtTheLimit]
            }
        }
        let innermost: [Any] = [
            [Any](), [nothing], [String: Int](), ["k": nothing], NSArray(), NSDictionary(),
            CGPoint(x: 1, y: 2), CGSize(width: 1, height: 2), CGRect(x: 1, y: 2, width: 3, height: 4),
        ]
        for value in innermost {
            XCTAssertNoThrow(try JSONValue.converting(arrays(limit - 1, around: value)), "\(type(of: value))")
            assertFails("nested more than 64 levels deep") {
                _ = try JSONValue.converting(self.arrays(limit, around: value))
            }
        }
        XCTAssertNoThrow(try JSONValue.converting(objectsAtTheLimit))
        XCTAssertNoThrow(try JSONValue.converting(dictionariesAtTheLimit))
        assertFails("nested more than 64 levels deep") { _ = try JSONValue.converting(objects) }
        assertFails("nested more than 64 levels deep") { _ = try JSONValue.converting(dictionaries) }
        // An optional around a container is not a level.
        let wrapped: [Int]?? = [1]
        XCTAssertNoThrow(try JSONValue.converting(arrays(limit - 1, around: wrapped as Any)))
        assertFails("nested more than 64 levels deep") {
            _ = try JSONValue.converting(self.arrays(limit, around: wrapped as Any))
        }
    }

    /// A value that already is a `JSONValue` is held to the same limit, alone and inside other
    /// containers.
    func testNestingIsLimitedForAValueThatIsAlreadyJSON() throws {
        let limit = JSONValue.maximumDepth
        func made(_ levels: Int, around innermost: JSONValue) -> JSONValue {
            var value = innermost
            for _ in 0..<levels {
                value = .array([value])
            }
            return value
        }
        for innermost in [JSONValue.array([]), .object([:]), .object(["k": .null])] {
            XCTAssertEqual(try JSONValue.converting(made(limit - 1, around: innermost)), made(limit - 1, around: innermost))
            assertFails("nested more than 64 levels deep") {
                _ = try JSONValue.converting(made(limit, around: innermost))
            }
        }
        var objects = JSONValue.object([:])
        for _ in 0..<limit {
            objects = .object(["k": objects])
        }
        assertFails("the value at $.k.k") { _ = try JSONValue.converting(objects) }
        // Half outside, half already converted: the levels add up.
        XCTAssertNoThrow(try JSONValue.converting(arrays(limit / 2, around: made(limit / 2 - 1, around: .array([])))))
        assertFails("nested more than 64 levels deep") {
            _ = try JSONValue.converting(self.arrays(limit / 2, around: made(limit / 2, around: .array([]))))
        }
    }

    /// The same limit on the path a probe takes.
    func testARecordNestedTooDeeplyIsRejected() throws {
        let r = Recorder(probeID: "M/A/p")
        assertFails("record(\"deep\"): the value at $") {
            try r.checkedRecord("deep", self.arrays(JSONValue.maximumDepth, around: [Any]()))
        }
        assertFails("nested more than 64 levels deep") {
            try r.checkedRecord("deep", self.arrays(JSONValue.maximumDepth, around: [Any]()))
        }
        try r.checkedRecord("deep", arrays(JSONValue.maximumDepth - 1, around: [Any]()))
    }

    func testThisBuildHoldsTheSetsOfObjectsAndOfGeometry() throws {
        XCTAssertNotNil(FoundationObjects.conversion)
        XCTAssertNotNil(GeometryValues.conversion)
        XCTAssertEqual(try FoundationObjects.conversion?.converting(NSNumber(value: 3), path: "$", depth: 0), .integer(3))
        XCTAssertEqual(try GeometryValues.conversion?.converting(CGPoint(x: 1, y: 2), path: "$", depth: 0), .array([.number(1), .number(2)]))
    }

    func testASetTakesNothingThatIsNotItsOwn() throws {
        final class Thing {}
        XCTAssertNil(try FoundationObjects.conversion?.converting(Thing(), path: "$", depth: 0) as JSONValue?)
        XCTAssertNil(try GeometryValues.conversion?.converting(Date(timeIntervalSinceReferenceDate: 0), path: "$", depth: 0) as JSONValue?)
        XCTAssertNil(try GeometryValues.conversion?.converting(1.5, path: "$", depth: 0) as JSONValue?)
        assertFails("the value at $[1], of type Thing, cannot be made into JSON") { _ = try JSONValue.converting([1, Thing()] as [Any]) }
        assertFails("the value at $.d, of type Date, cannot be made into JSON") { _ = try JSONValue.converting(["d": Date(timeIntervalSinceReferenceDate: 0)]) }
    }

    func testGeometryInsideContainersAndOptionalsIsConvertedAsBare() throws {
        let point: CGPoint? = CGPoint(x: 1, y: 2)
        XCTAssertEqual(try JSONValue.converting(point), .array([.number(1), .number(2)]))
        XCTAssertEqual(try JSONValue.converting([CGSize(width: 3, height: 4)]), .array([.array([.number(3), .number(4)])]))
        XCTAssertEqual(try JSONValue.converting(["r": CGRect(x: 1, y: 2, width: 3, height: 4)]), .object(["r": .array([.number(1), .number(2), .number(3), .number(4)])]))
        XCTAssertEqual(try JSONValue.converting(CGFloat(0.25)), .number(0.25))
        XCTAssertEqual(try JSONValue.converting(Optional(CGFloat(0.25))), .number(0.25))
    }
}
