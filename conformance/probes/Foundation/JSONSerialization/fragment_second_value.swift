// SPDX-License-Identifier: Apache-2.0
// U15: top-level fragment with fragmentsAllowed.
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

func probe_Foundation_JSONSerialization_fragment_second_value(_ r: Recorder) {
    do {
        let object = try JSONSerialization.jsonObject(with: Data("1 2".utf8), options: .fragmentsAllowed)
        r.record("value", object)
    } catch {
        r.record("error", describe(error))
    }
}
