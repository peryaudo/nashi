// SPDX-License-Identifier: Apache-2.0
// U18: reading an opened stream and equivalent data.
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
private func outcome(_ read: () throws -> Any) -> [String: Any] {
    do {
        return ["value": recordedJSON(try read())]
    } catch {
        return ["error": describe(error)]
    }
}

func probe_Foundation_JSONSerialization_h_read_stream_open(_ r: Recorder) {
    let data = Data("{\"a\":2}".utf8)
    let stream = InputStream(data: data)
    stream.open()
    defer { stream.close() }
    r.record("stream", outcome { try JSONSerialization.jsonObject(with: stream) })
    r.record("data", outcome { try JSONSerialization.jsonObject(with: data) })
}
