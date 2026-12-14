// SPDX-License-Identifier: Apache-2.0
// U24: key ordering and formatting.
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

func probe_Foundation_JSONSerialization_sorted_pretty(_ r: Recorder) {
    let keys = ["b", "a", "B", "10", "9", "é", "e", "ä", "_", "aa", "a b"]
    let dictionary = Dictionary(uniqueKeysWithValues: keys.enumerated().map { ($0.element, $0.offset) })
    do {
        let data = try JSONSerialization.data(withJSONObject: dictionary, options: [.sortedKeys, .prettyPrinted])
        r.record("text", String(decoding: data, as: UTF8.self))
        r.record("byteCount", data.count)
    } catch {
        r.record("error", describe(error))
    }
}
