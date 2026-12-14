// SPDX-License-Identifier: Apache-2.0
// U5: returned string classes.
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

func probe_Foundation_JSONSerialization_mutable_leaves_array(_ r: Recorder) {
    do {
        let object = try JSONSerialization.jsonObject(with: Data("[\"a\"]".utf8), options: .mutableLeaves)
        let string = (object as? NSArray)?.firstObject
        r.record("string", string is NSString)
        r.record("mutableString", string is NSMutableString)
    } catch {
        r.record("error", describe(error))
    }
}
