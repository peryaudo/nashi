// SPDX-License-Identifier: Apache-2.0
// U4: append through the returned mutable array.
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

func probe_Foundation_JSONSerialization_mutable_array_append(_ r: Recorder) {
    do {
        let object = try JSONSerialization.jsonObject(with: Data("[1]".utf8), options: .mutableContainers)
        if let array = object as? NSMutableArray {
            array.add(2)
            r.record("afterAppend", recordedJSON(array))
        } else {
            r.record("mutable", false)
        }
    } catch {
        r.record("error", describe(error))
    }
}
