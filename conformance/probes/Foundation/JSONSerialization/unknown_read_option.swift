// SPDX-License-Identifier: Apache-2.0
// U2: unknown reading option bit.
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

func probe_Foundation_JSONSerialization_unknown_read_option(_ r: Recorder) {
    do {
        let object = try JSONSerialization.jsonObject(with: Data("[1]".utf8), options: JSONSerialization.ReadingOptions(rawValue: 1 << 20))
        r.record("value", object)
    } catch {
        r.record("error", describe(error))
    }
}
