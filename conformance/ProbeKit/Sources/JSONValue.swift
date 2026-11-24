// SPDX-License-Identifier: Apache-2.0

import Foundation

/// A JSON value as ProbeKit writes it.
///
/// Integers and floating-point numbers are kept apart, because the comparator matches integers
/// exactly and floating-point numbers with a tolerance.
public enum JSONValue: Equatable, Sendable {
    case null
    case bool(Bool)
    case integer(Int64)
    /// Only for values above `Int64.max`; smaller unsigned values are `.integer`.
    case unsignedInteger(UInt64)
    case number(Double)
    case string(String)
    case array([JSONValue])
    case object([String: JSONValue])
}

/// Why a recorded value could not be made into JSON.
struct JSONConversionError: Error, Equatable, CustomStringConvertible {
    /// Where in the recorded value the offending part is, for example `$[2].name`.
    var path: String
    var typeName: String
    var hint: String

    var description: String {
        "the value at \(path), of type \(typeName), cannot be made into JSON" + (hint.isEmpty ? "" : " (\(hint))")
    }
}

extension JSONValue {
    /// Rounds to 6 decimal places, half away from zero: the double nearest to what `numberText`
    /// writes. Non-finite values and values too large to have a fractional part are returned
    /// unchanged.
    public static func rounded6(_ value: Double) -> Double {
        guard decimalParts(value) != nil, let rounded = Double(numberText(value)) else { return value }
        return rounded
    }

    /// The string a non-finite number is written as, which is what the comparator's contract
    /// (`tools/comparator/README.md`, "Documents") says arrives for one: "NaN", "+Infinity", or
    /// "-Infinity"; nil for a finite number.
    static func nonFiniteName(_ value: Double) -> String? {
        if value.isNaN { return "NaN" }
        if value.isInfinite { return value < 0 ? "-Infinity" : "+Infinity" }
        return nil
    }

    /// The whole part and the millionths of `value` after rounding to 6 decimal places, half away
    /// from zero, or nil when `value` is not finite or is at least 2^53 in magnitude (and so has
    /// no fractional part).
    static func decimalParts(_ value: Double) -> (negative: Bool, whole: UInt64, millionths: UInt64)? {
        let magnitude = value.magnitude
        guard magnitude < 9_007_199_254_740_992 else { return nil }  // also false for NaN
        let wholePart = magnitude.rounded(.towardZero)
        var whole = UInt64(wholePart)
        var millionths = roundedMillionths(magnitude - wholePart)
        if millionths >= 1_000_000 {
            millionths -= 1_000_000
            whole += 1
        }
        let isZero = whole == 0 && millionths == 0
        return (value < 0 && !isZero, whole, millionths)
    }

    /// `fraction`, which is at least 0 and below 1, times one million and rounded to a whole
    /// number, half away from zero. The decision is made on the exact product: the product computed
    /// in floating point is itself rounded, and what that rounding lost is recovered exactly with a
    /// fused multiply-add.
    static func roundedMillionths(_ fraction: Double) -> UInt64 {
        let product = fraction * 1_000_000
        guard product >= 0.25 else { return 0 }
        let lost = (-product).addingProduct(fraction, 1_000_000)
        let below = product.rounded(.down)
        let rest = product - below
        let up = rest > 0.5 || (rest == 0.5 && lost >= 0)
        return UInt64(below) + (up ? 1 : 0)
    }

    /// The JSON text of a floating-point number: rounded to 6 decimal places, always written with a
    /// fractional part or an exponent so that it stays distinguishable from an integer.
    /// JSON has no non-finite numbers; one is written as the string `"NaN"`, `"+Infinity"`, or
    /// `"-Infinity"`.
    static func numberText(_ value: Double) -> String {
        if let name = nonFiniteName(value) {
            return stringText(name)
        }
        guard let parts = decimalParts(value) else {
            return value.description  // "9007199254740992.0" or "1e+300": both valid JSON numbers
        }
        var fraction = String(parts.millionths)
        fraction = String(repeating: "0", count: 6 - fraction.count) + fraction
        while fraction.count > 1 && fraction.hasSuffix("0") {
            fraction.removeLast()
        }
        return (parts.negative ? "-" : "") + String(parts.whole) + "." + fraction
    }

    static func stringText(_ string: String) -> String {
        var out = "\""
        for scalar in string.unicodeScalars {
            switch scalar {
            case "\"": out += "\\\""
            case "\\": out += "\\\\"
            case "\n": out += "\\n"
            case "\r": out += "\\r"
            case "\t": out += "\\t"
            default:
                if scalar.value < 0x20 || scalar.value == 0x7F {
                    let hex = String(scalar.value, radix: 16)
                    out += "\\u" + String(repeating: "0", count: 4 - hex.count) + hex
                } else {
                    out.unicodeScalars.append(scalar)
                }
            }
        }
        return out + "\""
    }

    /// Keys in the order they are written: by their UTF-8 bytes, which does not depend on the platform's collation.
    static func sortedKeys(_ object: [String: JSONValue]) -> [String] {
        object.keys.sorted { Array($0.utf8).lexicographicallyPrecedes(Array($1.utf8)) }
    }

    /// The text of this value. The same value gives the same bytes on every platform: keys are
    /// sorted and numbers are formatted by ProbeKit itself.
    ///
    /// With `pretty`, containers are broken over lines with two-space indentation, except that an
    /// array of scalars stays on one line.
    public func serialized(pretty: Bool = false) -> String {
        var out = ""
        write(to: &out, pretty: pretty, depth: 0)
        return out
    }

    private var isScalar: Bool {
        switch self {
        case .array, .object: return false
        default: return true
        }
    }

    private func write(to out: inout String, pretty: Bool, depth: Int) {
        switch self {
        case .null: out += "null"
        case .bool(let value): out += value ? "true" : "false"
        case .integer(let value): out += String(value)
        case .unsignedInteger(let value): out += String(value)
        case .number(let value): out += JSONValue.numberText(value)
        case .string(let value): out += JSONValue.stringText(value)
        case .array(let elements):
            if elements.isEmpty {
                out += "[]"
                return
            }
            let broken = pretty && !elements.allSatisfy { $0.isScalar }
            let inner = String(repeating: "  ", count: depth + 1)
            out += "["
            for (index, element) in elements.enumerated() {
                if index > 0 { out += broken ? "," : (pretty ? ", " : ",") }
                if broken { out += "\n" + inner }
                element.write(to: &out, pretty: pretty, depth: depth + 1)
            }
            if broken { out += "\n" + String(repeating: "  ", count: depth) }
            out += "]"
        case .object(let members):
            if members.isEmpty {
                out += "{}"
                return
            }
            let inner = String(repeating: "  ", count: depth + 1)
            out += "{"
            for (index, key) in JSONValue.sortedKeys(members).enumerated() {
                if index > 0 { out += "," }
                if pretty { out += "\n" + inner }
                out += JSONValue.stringText(key) + (pretty ? ": " : ":")
                members[key]!.write(to: &out, pretty: pretty, depth: depth + 1)
            }
            if pretty { out += "\n" + String(repeating: "  ", count: depth) }
            out += "}"
        }
    }
}

extension JSONValue {
    /// How many arrays and dictionaries may lie inside one another in a recorded value, the
    /// outermost included. A point, size, or rectangle counts as the array it is written as.
    static let maximumDepth = 64

    /// Refuses the container `value` when `depth` containers already lie around it, whatever it
    /// holds.
    private static func checkNesting(of value: Any, path: String, depth: Int) throws {
        if depth >= maximumDepth {
            throw JSONConversionError(path: path, typeName: "\(type(of: value))", hint: "nested more than \(maximumDepth) levels deep")
        }
    }

    /// Applies the nesting limit to a value that already is a `JSONValue` and has `depth`
    /// containers around it.
    private static func checkNesting(ofConverted value: JSONValue, path: String, depth: Int) throws {
        switch value {
        case .array(let elements):
            try checkNesting(of: value, path: path, depth: depth)
            for (index, element) in elements.enumerated() {
                try checkNesting(ofConverted: element, path: "\(path)[\(index)]", depth: depth + 1)
            }
        case .object(let members):
            try checkNesting(of: value, path: path, depth: depth)
            for key in sortedKeys(members) {
                if let member = members[key] {
                    try checkNesting(ofConverted: member, path: "\(path).\(key)", depth: depth + 1)
                }
            }
        case .null, .bool, .integer, .unsignedInteger, .number, .string:
            break
        }
    }

    /// Converts a value passed to `Recorder.record`.
    ///
    /// Accepted: `nil`, `Bool`, the integer types, `Double`, `Float`, `CGFloat`, `String`,
    /// `Substring`, `Character`, `CGPoint` (`[x, y]`), `CGSize` (`[width, height]`), `CGRect`
    /// (`[x, y, width, height]`), optionals, arrays (`Array`, `ArraySlice`, `ContiguousArray`) and
    /// dictionaries with string keys of any of these, and the Foundation objects
    /// `NSNull`, `NSNumber`, `NSString`, `NSArray`, and `NSDictionary` with string keys.
    /// A `JSONValue` is taken as it is.
    /// Everything else is an error, including sets, whose order is not defined, a dictionary that
    /// holds a key twice, and more than `maximumDepth` arrays and dictionaries inside one
    /// another, empty ones included.
    static func converting(_ value: Any?, path: String = "$", depth: Int = 0) throws -> JSONValue {
        guard let value = value else { return .null }
        // An optional is unwrapped before any cast: where Foundation objects bridge, a cast would
        // look through it and take an NSNumber for a Bool or an Int.
        let mirror = Mirror(reflecting: value)
        if mirror.displayStyle == .optional {
            return try converting(mirror.children.first?.value, path: path, depth: depth)
        }
        if type(of: value) is AnyClass {
            return try convertingObject(value, path: path, depth: depth)
        }
        switch value {
        case let v as JSONValue:
            try checkNesting(ofConverted: v, path: path, depth: depth)
            return v
        case let v as Bool: return .bool(v)
        case let v as String: return .string(v)
        case let v as Substring: return .string(String(v))
        case let v as Character: return .string(String(v))
        case let v as Int: return .integer(Int64(v))
        case let v as Int8: return .integer(Int64(v))
        case let v as Int16: return .integer(Int64(v))
        case let v as Int32: return .integer(Int64(v))
        case let v as Int64: return .integer(v)
        case let v as UInt: return unsigned(UInt64(v))
        case let v as UInt8: return .integer(Int64(v))
        case let v as UInt16: return .integer(Int64(v))
        case let v as UInt32: return .integer(Int64(v))
        case let v as UInt64: return unsigned(v)
        case let v as Double: return .number(v)
        case let v as Float: return .number(Double(v))
        case let v as CGFloat: return .number(Double(v))
        case let v as CGPoint:
            try checkNesting(of: value, path: path, depth: depth)
            return .array([.number(Double(v.x)), .number(Double(v.y))])
        case let v as CGSize:
            try checkNesting(of: value, path: path, depth: depth)
            return .array([.number(Double(v.width)), .number(Double(v.height))])
        case let v as CGRect:
            try checkNesting(of: value, path: path, depth: depth)
            return .array([
                .number(Double(v.origin.x)), .number(Double(v.origin.y)),
                .number(Double(v.size.width)), .number(Double(v.size.height)),
            ])
        default: break
        }
        switch mirror.displayStyle {
        case .collection:
            try checkNesting(of: value, path: path, depth: depth)
            var elements: [JSONValue] = []
            for (index, child) in mirror.children.enumerated() {
                elements.append(try converting(child.value, path: "\(path)[\(index)]", depth: depth + 1))
            }
            return .array(elements)
        case .dictionary:
            try checkNesting(of: value, path: path, depth: depth)
            var members: [String: JSONValue] = [:]
            for child in mirror.children {
                let pair = Mirror(reflecting: child.value).children.map { $0.value }
                guard pair.count == 2, type(of: pair[0]) == String.self, let key = pair[0] as? String else {
                    throw JSONConversionError(path: path, typeName: "\(type(of: value))", hint: "dictionary keys must be String")
                }
                try add(key, try converting(pair[1], path: "\(path).\(key)", depth: depth + 1), to: &members, path: path, typeName: "\(type(of: value))")
            }
            return .object(members)
        case .set:
            throw JSONConversionError(path: path, typeName: "\(type(of: value))", hint: "a set has no defined order; record a sorted array")
        default:
            throw JSONConversionError(path: path, typeName: "\(type(of: value))", hint: "")
        }
    }

    private static func add(_ key: String, _ member: JSONValue, to members: inout [String: JSONValue], path: String, typeName: String) throws {
        if members.updateValue(member, forKey: key) != nil {
            throw JSONConversionError(path: path, typeName: typeName, hint: "the key \"\(key)\" occurs twice")
        }
    }

    private static func unsigned(_ value: UInt64) -> JSONValue {
        value <= UInt64(Int64.max) ? .integer(Int64(value)) : .unsignedInteger(value)
    }

    /// Whether `number` was made from a `Bool`. On Apple platforms the two boolean objects are
    /// singletons and report the same type code as an 8-bit integer; where they are not
    /// singletons a boolean reports the type code "B".
    private static func isBoolean(_ number: NSNumber) -> Bool {
        number === NSNumber(value: true) || number === NSNumber(value: false) || String(cString: number.objCType) == "B"
    }

    private static func convertingObject(_ value: Any, path: String, depth: Int) throws -> JSONValue {
        if value is NSNull { return .null }
        if let number = value as? NSNumber {
            if isBoolean(number) { return .bool(number.boolValue) }
            switch String(cString: number.objCType) {
            case "d", "f": return .number(number.doubleValue)
            case "Q": return unsigned(number.uint64Value)
            default: return .integer(number.int64Value)
            }
        }
        if value is NSString, let string = value as? String { return .string(string) }
        if value is NSArray, let elements = value as? [Any] {
            try checkNesting(of: value, path: path, depth: depth)
            var out: [JSONValue] = []
            for (index, element) in elements.enumerated() {
                out.append(try converting(element, path: "\(path)[\(index)]", depth: depth + 1))
            }
            return .array(out)
        }
        if value is NSDictionary, let pairs = value as? [AnyHashable: Any] {
            try checkNesting(of: value, path: path, depth: depth)
            var members: [String: JSONValue] = [:]
            for (anyKey, member) in pairs {
                guard let key = anyKey.base as? String else {
                    throw JSONConversionError(path: path, typeName: "\(type(of: value))", hint: "dictionary keys must be String")
                }
                try add(key, try converting(member, path: "\(path).\(key)", depth: depth + 1), to: &members, path: path, typeName: "\(type(of: value))")
            }
            return .object(members)
        }
        throw JSONConversionError(path: path, typeName: "\(type(of: value))", hint: "")
    }
}
