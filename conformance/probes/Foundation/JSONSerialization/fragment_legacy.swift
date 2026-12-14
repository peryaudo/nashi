// SPDX-License-Identifier: Apache-2.0
// U15: top-level fragment with the deprecated option.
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

func probe_Foundation_JSONSerialization_fragment_legacy(_ r: Recorder) {
    do {
        let object = try JSONSerialization.jsonObject(with: Data("\"a\"".utf8), options: .allowFragments)
        r.record("value", object)
    } catch {
        r.record("error", describe(error))
    }
}
