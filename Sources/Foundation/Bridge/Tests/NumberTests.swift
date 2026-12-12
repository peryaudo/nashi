// SPDX-License-Identifier: Apache-2.0

// Tests of NSValue, NSNumber and the bridge of the numeric types on the Nashi target
// (Sources/Foundation/Number, NumberBridging.swift of ThirdParty/swift-overlay) beside the probes
// of Foundation/NSNumber, which judge everything the oracle recorded: the selectors, the values
// it did not record, the choices the spec memo names as unobserved, the calls that end the
// process, and what the compiler accepts. They lie in this target because it is the one of Foundation
// that the package holds; they share its one build of the modules (FrameworkBuild.swift).

import Foundation
import XCTest

private let numberPrograms = repository.appendingPathComponent("Sources/Foundation/Number/Tests/Programs")

final class NumberTests: XCTestCase {
    /// The selectors, the stored types, the conversions, comparison and hash, the layout of
    /// type encodings, the description with a locale, and the bridge of every numeric type.
    func testSelectorsStoredTypesConversionsEncodingsLocalesAndTheBridge() throws {
        try expectChecks(142, of: try FrameworkBuild.made().program("Numbers", in: numberPrograms))
    }

    /// A call that breaks a stated precondition ends the process in that call, with a message
    /// that names the member, and is not an unimplemented member.
    func testBrokenPreconditionsEndTheProcess() throws {
        let program = try FrameworkBuild.made().program("Numbers", in: numberPrograms)
        let size = "NSValue.getValue(_:size:): the size must be the size of the type the value holds"
        let encoding = "NSValue.init(bytes:objCType:): the encoding must be one of a type of constant length"
        var cases = [("get-value-size-smaller", size), ("get-value-size-larger", size), ("get-value-size-selector", size), ("number-get-value-size", size),
                     ("pointer-of-int32", "NSValue.pointerValue: the value must hold an item of the size of a pointer"),
                     ("object-of-range", "NSValue.nonretainedObjectValue: the value must hold an item of the size of a pointer"),
                     ("range-of-pointer", "NSValue.rangeValue: the value must hold an item of the size of a range"),
                     ("force-cast-int", "Unable to bridge NSNumber to Int"), ("force-cast-bool", "Unable to bridge NSNumber to Bool"),
                     ("force-cast-float", "Unable to bridge NSNumber to Float")]
        for text in ["", "v", "x", "D", "ii", "i ", "{P=ii", "{P}", "{=i}x", "[i]", "[4i", "[4v]", "b3", "{P=b3}", "(U)", "^", "^{P", "@\"NSString", "?"] {
            cases.append(("encoding:" + text, encoding))
        }
        for (argument, message) in cases {
            let ended = try execute([program.path, argument], seconds: 120)
            XCTAssertTrue(ended.signalled, "\(argument): status \(ended.status)")
            XCTAssertEqual(ended.output, "", argument)
            XCTAssertTrue(ended.errors.contains("Fatal error: " + message), "\(argument): \(ended.errors)")
            XCTAssertFalse(ended.errors.contains("unimplemented API"), "\(argument): \(ended.errors)")
        }
    }

    /// The declarations have the types the documentation states; the labelled initializers,
    /// the initializers of a value on a number, and the two classes without an argument are
    /// refused, as the spec memo says ("What Nashi declares").
    func testDeclarationsHaveTheDocumentedSwiftTypes() throws {
        let frameworks = try FrameworkBuild.made()
        let accepted = try frameworks.typeCheck("""
            import Foundation
            func sendable<T: Sendable>(_: T) {}
            func coded<T: NSSecureCoding & NSCoding & NSCopying & Hashable & CVarArg & CustomStringConvertible & CustomDebugStringConvertible>(_: T.Type) {}
            var word: Int64 = 1
            let value = NSValue(bytes: &word, objCType: "q")
            let other: NSValue = NSValue(&word, withObjCType: "q")
            let made: [NSValue] = [NSValue(pointer: nil), NSValue(nonretainedObject: nil), NSValue(range: NSRange(location: 0, length: NSNotFound))]
            let type: UnsafePointer<CChar> = value.objCType
            let pointer: UnsafeMutableRawPointer? = value.pointerValue
            let object: Any? = value.nonretainedObjectValue
            let range: NSRange = value.rangeValue
            let stored: (Int32?, NSRange?) = (value.value(of: Int32.self), value.value(of: NSRange.self))
            let numbers: [NSNumber] = [NSNumber(value: true), NSNumber(value: Int8(1)), NSNumber(value: UInt8(1)), NSNumber(value: Int16(1)), NSNumber(value: UInt16(1)),
                                       NSNumber(value: Int32(1)), NSNumber(value: UInt32(1)), NSNumber(value: Int(1)), NSNumber(value: UInt(1)), NSNumber(value: Int64(1)),
                                       NSNumber(value: UInt64(1)), NSNumber(value: Float(1)), NSNumber(value: Double(1)), NSNumber(value: 1), NSNumber(value: 1.5),
                                       NSNumber(integerLiteral: 1), NSNumber(floatLiteral: 1), NSNumber(booleanLiteral: true), 1, 1.5, true]
            let number = numbers[0]
            let read: (Bool, Int8, UInt8, Int16, UInt16, Int32, UInt32, Int, UInt, Int64, UInt64, Float, Double, Decimal, String) =
                (number.boolValue, number.int8Value, number.uint8Value, number.int16Value, number.uint16Value, number.int32Value, number.uint32Value, number.intValue,
                 number.uintValue, number.int64Value, number.uint64Value, number.floatValue, number.doubleValue, number.decimalValue, number.stringValue)
            let text: [String] = [number.description(withLocale: nil), number.description(withLocale: Locale(identifier: "en_US")),
                                  number.description(withLocale: NSLocale(localeIdentifier: "en_US"))]
            let order: ComparisonResult = number.compare(numbers[1])
            let equal: [Bool] = [number.isEqual(to: numbers[1]), number.isEqual(to: value), value.isEqual(to: number), number == numbers[1], number.isEqual(nil)]
            number.isEqual(to: number)
            number.compare(number)
            value.isEqual(to: value)
            number.description(withLocale: nil)
            let converted: (Int, Int?, Double, Double?, Bool, Bool?) = (Int(truncating: number), Int(exactly: number), Double(truncating: number), Double(exactly: number),
                                                                         Bool(truncating: number), Bool(exactly: number))
            let int = 1, double = 1.5, bool = true
            let bridged: [NSNumber] = [int as NSNumber, double as NSNumber, bool as NSNumber, Int8(1) as NSNumber, UInt64(1) as NSNumber, Float(1) as NSNumber]
            let back: (Int?, Double?, Bool?, Bool, UInt16?) = (number as? Int, number as? Double, number as? Bool, number is Int, number as? UInt16)
            let optional: NSNumber? = Optional(int) as NSNumber?
            let copy: Any = number.copy()
            sendable(number)
            coded(NSNumber.self)
            coded(NSValue.self)
            func same(_ one: NSCoding, _ other: NSSecureCoding) -> Bool { one === other }
            final class Holder { weak var coding: NSCoding?; weak var secure: NSSecureCoding? }
            let codings: (AnyObject, Bool, Protocol, Protocol) = (number as NSCoding, same(number, value), NSCoding.self, NSSecureCoding.self)
            _ = (other, made, type, pointer, object, range, stored, read, text, order, equal, converted, bridged, back, optional, copy, codings, Holder().coding, Holder().secure)

            """, name: "number-accepted")
        XCTAssertEqual(accepted.status, 0, accepted.everything)
        XCTAssertEqual(accepted.everything, "")
        let deprecated = try frameworks.typeCheck("import Foundation\nlet number = NSNumber(value: 1)\n_ = (Int(number), Double(number), Bool(number))\n", name: "number-deprecated")
        XCTAssertEqual(deprecated.status, 0, deprecated.everything)
        for column in [6, 19, 35] {
            XCTAssertTrue(deprecated.errors.contains("main.swift:3:\(column): warning: 'init(_:)' is deprecated: replaced by 'init(truncating:)'"), "\(column): \(deprecated.errors)")
        }
        var refused = ["NSValue()", "NSNumber()", "NSNumber(range: NSRange(location: 0, length: 0))", "NSNumber(pointer: nil)", "NSNumber(nonretainedObject: nil)",
                       "{ (p: UnsafeRawPointer) in NSNumber(bytes: p, objCType: \"i\") }", "{ (p: UnsafeRawPointer) in NSNumber(p, withObjCType: \"i\") }",
                       "NSNumber(value: 1).value(of: Int.self) as Int", "NSNumber(value: \"1\")", "NSLocale()", "NSNumber(value: 1).copy() as NSNumber"]
        for label in ["bool: true", "char: 1", "unsignedChar: 1", "short: 1", "unsignedShort: 1", "int: 1", "unsignedInt: 1", "integer: 1", "unsignedInteger: 1", "longLong: 1",
                      "unsignedLongLong: 1", "float: 1", "double: 1"] {
            refused.append("NSNumber(\(label))")
        }
        // The two coding protocols are Objective-C protocols, which only a class conforms to.
        for declaration in ["struct S: NSCoding {}", "struct S: NSSecureCoding {}", "enum E: NSCoding {}"] {
            let ended = try frameworks.typeCheck("import Foundation\n\(declaration)\n", name: "number-refused")
            XCTAssertEqual(ended.status, 1, "\(declaration)\n\(ended.everything)")
            XCTAssertTrue(ended.errors.contains("error:"), "\(declaration)\n\(ended.errors)")
        }
        for line in refused {
            let ended = try frameworks.typeCheck("import Foundation\n_ = \(line)\n", name: "number-refused")
            XCTAssertEqual(ended.status, 1, "\(line)\n\(ended.everything)")
            XCTAssertTrue(ended.errors.contains("error:"), "\(line)\n\(ended.errors)")
        }
    }
}
