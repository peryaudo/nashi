// SPDX-License-Identifier: Apache-2.0
// U24: sorted key ordering with pretty printing.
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

func probe_Foundation_JSONSerialization_h_sorted_pretty(_ r: Recorder) {
    do {
        let data = try JSONSerialization.data(withJSONObject: ["Z": 1, "z": 2, "11": 3, "2": 4, "ö": 5, "o": 6], options: [.sortedKeys, .prettyPrinted])
        r.record("text", String(decoding: data, as: UTF8.self))
        r.record("byteCount", data.count)
    } catch {
        r.record("error", describe(error))
    }
}
