// SPDX-License-Identifier: Apache-2.0
// U6: the parsed number's public representations.
import Foundation
import ProbeKit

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

func probe_Foundation_JSONSerialization_number_double_overflow(_ r: Recorder) {
    do {
        let object = try JSONSerialization.jsonObject(with: Data("[1.7976931348623157e309]".utf8), options: [])
        let number = (object as? NSArray)?.firstObject as? NSNumber
        r.record("isNumber", number != nil)
        if let number {
            r.record("objCType", String(cString: number.objCType))
            r.record("decimal", number is NSDecimalNumber)
            r.record("double", String(number.doubleValue))
            r.record("int64", number.int64Value)
            r.record("uint64", number.uint64Value)
            r.record("string", number.stringValue)
        }
    } catch {
        r.record("error", describe(error))
    }
}
