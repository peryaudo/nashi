// SPDX-License-Identifier: Apache-2.0
// Reading errors: syntax and diagnostic information.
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

func probe_Foundation_JSONSerialization_syntax_invalid_unicode_escape(_ r: Recorder) {
    do {
        let object = try JSONSerialization.jsonObject(with: Data("[\"\\u00Q0\"]".utf8), options: [])
        r.record("value", object)
    } catch {
        r.record("error", describe(error))
    }
}
