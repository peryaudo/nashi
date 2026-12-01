// SPDX-License-Identifier: Apache-2.0

import Foundation

// The set of Foundation objects (README.md, "Source sets"): what `Recorder.record` takes of the
// classes of Foundation. A build leaves this file out where those classes do not exist.

extension FoundationObjects: ValueConversion {
    /// Whether `number` was made from a `Bool`. On Apple platforms the two boolean objects are
    /// singletons and report the same type code as an 8-bit integer; where they are not
    /// singletons a boolean reports the type code "B".
    private static func isBoolean(_ number: NSNumber) -> Bool {
        number === NSNumber(value: true) || number === NSNumber(value: false) || String(cString: number.objCType) == "B"
    }

    static func converting(_ value: Any, path: String, depth: Int) throws -> JSONValue? {
        if value is NSNull { return .null }
        if let number = value as? NSNumber {
            if isBoolean(number) { return .bool(number.boolValue) }
            switch String(cString: number.objCType) {
            case "d", "f": return .number(number.doubleValue)
            case "Q": return JSONValue.unsigned(number.uint64Value)
            default: return .integer(number.int64Value)
            }
        }
        if value is NSString, let string = value as? String { return .string(string) }
        if value is NSArray, let elements = value as? [Any] {
            try JSONValue.checkNesting(of: value, path: path, depth: depth)
            var out: [JSONValue] = []
            for (index, element) in elements.enumerated() {
                out.append(try JSONValue.converting(element, path: "\(path)[\(index)]", depth: depth + 1))
            }
            return .array(out)
        }
        if value is NSDictionary, let pairs = value as? [AnyHashable: Any] {
            try JSONValue.checkNesting(of: value, path: path, depth: depth)
            var members: [String: JSONValue] = [:]
            for (anyKey, member) in pairs {
                guard let key = anyKey.base as? String else {
                    throw JSONConversionError(path: path, typeName: "\(type(of: value))", hint: "dictionary keys must be String")
                }
                try JSONValue.add(key, try JSONValue.converting(member, path: "\(path).\(key)", depth: depth + 1), to: &members, path: path, typeName: "\(type(of: value))")
            }
            return .object(members)
        }
        return nil
    }
}
