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
            (0.000001, "0.000001"), (1e-7, "0.0"), (5e-324, "0.0"),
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
        }
    }

    func testScalarsAndTypeDistinction() {
        XCTAssertEqual(JSONValue.null.serialized(), "null")
        XCTAssertEqual(JSONValue.bool(true).serialized(), "true")
        XCTAssertEqual(JSONValue.bool(false).serialized(), "false")
        XCTAssertEqual(JSONValue.integer(1).serialized(), "1")
        XCTAssertEqual(JSONValue.number(1).serialized(), "1.0")
        XCTAssertEqual(JSONValue.integer(.min).serialized(), "-9223372036854775808")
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
        XCTAssertEqual(try JSONValue.converting(JSONValue.array([.null])), .array([.null]))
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
        XCTAssertEqual(failure(Custom())?.path, "$")
        XCTAssertNotNil(failure(Choice.a))
        XCTAssertNotNil(failure((1, 2)))
        XCTAssertNotNil(failure(Set([1])))
        XCTAssertNotNil(failure([1: "a"]))
        XCTAssertNotNil(failure(Date(timeIntervalSinceReferenceDate: 0)))
        XCTAssertNotNil(failure({ 1 }))
        XCTAssertEqual(failure(["a": [1, Custom()] as [Any]])?.path, "$.a[1]")
        XCTAssertEqual(failure([[0], [Custom()]] as [[Any]])?.path, "$[1][0]")
        XCTAssertTrue(failure(Custom())?.description.contains("Custom") ?? false)
    }
}
