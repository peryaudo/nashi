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
            (Double(Float(0.1)), "0.1"),
        ]
        for (value, expected) in cases {
            XCTAssertEqual(JSONValue.number(value).serialized(), expected, "for \(value)")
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
        for value in values where value.isNormal && value < 1_099_511_627_776 {
            let expected = exactMillionths(value)
            for signed in [value, -value] {
                let parts = try XCTUnwrap(JSONValue.decimalParts(signed), "\(signed)")
                XCTAssertEqual(parts.whole * 1_000_000 + parts.millionths, expected, "for \(signed)")
                XCTAssertLessThan(parts.millionths, 1_000_000, "for \(signed)")
                XCTAssertEqual(parts.negative, signed < 0 && expected != 0, "for \(signed)")
            }
        }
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
            (4503599627370496.5, "4503599627370496.5"),
            (9007199254740991, "9007199254740991.0"),
            (9007199254740992, "9007199254740992.0"), (-9007199254740992, "-9007199254740992.0"),
            (1e16, "1e+16"), (1e300, "1e+300"), (-1e300, "-1e+300"),
            (.greatestFiniteMagnitude, "1.7976931348623157e+308"),
        ]
        for (value, expected) in cases {
            let text = JSONValue.number(value).serialized()
            XCTAssertEqual(text, expected, "for \(value)")
            let parsed = try JSONSerialization.jsonObject(with: Data("[\(text)]".utf8)) as? [Double]
            XCTAssertEqual(parsed, [value])
        }
    }

    /// A number that is not finite is never written as a number or as a string a probe could record.
    func testNonFiniteNumbers() throws {
        XCTAssertEqual(JSONValue.number(.nan).serialized(), "{\"$nonFinite\": \"NaN\"}")
        XCTAssertEqual(JSONValue.number(-.nan).serialized(), "{\"$nonFinite\": \"NaN\"}")
        XCTAssertEqual(JSONValue.number(.signalingNaN).serialized(), "{\"$nonFinite\": \"NaN\"}")
        XCTAssertEqual(JSONValue.number(.infinity).serialized(), "{\"$nonFinite\": \"+Infinity\"}")
        XCTAssertEqual(JSONValue.number(-.infinity).serialized(), "{\"$nonFinite\": \"-Infinity\"}")
        XCTAssertNotEqual(JSONValue.number(.nan).serialized(), JSONValue.string("NaN").serialized())
        XCTAssertNotEqual(JSONValue.number(.infinity).serialized(), JSONValue.string("+Infinity").serialized())
        XCTAssertEqual(try JSONValue.converting(Float.infinity).serialized(), "{\"$nonFinite\": \"+Infinity\"}")
        XCTAssertEqual(try JSONValue.converting(CGFloat.nan).serialized(), "{\"$nonFinite\": \"NaN\"}")

        let text = JSONValue.array([.number(.nan), .number(1)]).serialized(pretty: true)
        XCTAssertEqual(text, "[{\"$nonFinite\": \"NaN\"}, 1.0]")
        let parsed = try JSONSerialization.jsonObject(with: Data(text.utf8)) as? [Any]
        XCTAssertEqual((parsed?.first as? [String: String])?["$nonFinite"], "NaN")

        // No recorded dictionary can be mistaken for one.
        assertFails("the key \"$nonFinite\" is reserved") {
            _ = try JSONValue.converting(["$nonFinite": "NaN"])
        }
        assertFails("the key \"$nonFinite\" is reserved") {
            _ = try JSONValue.converting(NSDictionary(dictionary: [NSString(string: "$nonFinite"): NSString(string: "NaN")]))
        }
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

    func testConversionRejectsWhatIsNotJSON() {
        struct Custom {}
        enum Choice { case a }
        func failure(_ value: Any?) -> JSONConversionError? {
            do {
                _ = try JSONValue.converting(value)
                return nil
            } catch {
                return error as? JSONConversionError
            }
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

    /// A key stated twice is an error and never a silent choice of one of the values. Whether
    /// `KeyValuePairs` is accepted at all is left to how it reflects; if it is, it is an object.
    func testAKeyStatedTwiceIsRejected() {
        let pairs: KeyValuePairs<String, Int> = ["a": 1, "b": 2, "a": 3]
        XCTAssertThrowsError(try JSONValue.converting(pairs))
        let distinct: KeyValuePairs<String, Int> = ["a": 1, "b": 2]
        if let converted = try? JSONValue.converting(distinct) {
            XCTAssertEqual(converted, .object(["a": .integer(1), "b": .integer(2)]))
            assertFails("the key \"a\" occurs twice") {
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
}
