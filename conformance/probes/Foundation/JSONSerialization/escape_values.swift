// SPDX-License-Identifier: Apache-2.0
// U9–U12: accepted syntax and decoded value.
import CoreFoundation
import Foundation
import ProbeKit

private func recordedJSON(_ value: Any) -> JSONValue {
    switch value {
    case is NSNull:
        return .null
    case let object as [String: Any]:
        return .object(object.mapValues(recordedJSON))
    case let array as [Any]:
        return .array(array.map(recordedJSON))
    case let number as NSNumber:
        if CFGetTypeID(number) == CFBooleanGetTypeID() {
            return .bool(number.boolValue)
        }
        switch String(cString: number.objCType) {
        case "f", "d": return .number(number.doubleValue)
        case "C", "S", "I", "L", "Q": return .unsignedInteger(number.uint64Value)
        default: return .integer(number.int64Value)
        }
    case let string as String:
        return .string(string)
    default:
        preconditionFailure("Unexpected JSON value: \(type(of: value))")
    }
}

private func describe(_ error: Error) -> [String: Any] {
    let error = error as NSError
    var result: [String: Any] = [
        "domain": error.domain,
        "code": error.code,
        "userInfo": error.userInfo.mapValues { String(describing: $0) },
    ]
    if let index = error.userInfo["NSJSONSerializationErrorIndex"] as? NSNumber {
        result["index"] = index.intValue
    }
    return result
}

func probe_Foundation_JSONSerialization_escape_values(_ r: Recorder) {
    do {
        let object = try JSONSerialization.jsonObject(with: Data("[\"\\/\",\"\\u0000\",\"é\",\"😀\",\"\\ud83d\\ude00\"]".utf8), options: [])
        r.record("value", recordedJSON(object))
    } catch {
        r.record("error", describe(error))
    }
}
