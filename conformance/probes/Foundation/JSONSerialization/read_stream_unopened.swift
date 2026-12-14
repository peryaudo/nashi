// SPDX-License-Identifier: Apache-2.0
// U18: reading a stream that was never opened.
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

func probe_Foundation_JSONSerialization_read_stream_unopened(_ r: Recorder) {
    let stream = InputStream(data: Data("[1]".utf8))
    r.record("statusBeforeOpen", stream.streamStatus.rawValue)
    stream.open()
    defer { stream.close() }
    do {
        let object = try JSONSerialization.jsonObject(with: stream)
        r.record("openedStreamValue", recordedJSON(object))
    } catch {
        let error = error as NSError
        r.record("openedStreamError", ["domain": error.domain, "code": error.code] as [String: Any])
    }
}
