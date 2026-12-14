// SPDX-License-Identifier: Apache-2.0
// U14: invalid UTF-8 inside a string.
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

func probe_Foundation_JSONSerialization_invalid_utf8(_ r: Recorder) {
    do {
        let object = try JSONSerialization.jsonObject(with: Data([0x5B, 0x22, 0xFF, 0x22, 0x5D]), options: [])
        r.record("value", object)
    } catch {
        r.record("error", describe(error))
    }
}
