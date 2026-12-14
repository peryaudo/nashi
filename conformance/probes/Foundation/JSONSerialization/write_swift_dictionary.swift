// SPDX-License-Identifier: Apache-2.0
// U27: writing a heterogeneous Swift dictionary.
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

func probe_Foundation_JSONSerialization_write_swift_dictionary(_ r: Recorder) {
    let value: [String: Any] = ["integer": 3, "boolean": true, "text": "oak"]
    do {
        let data = try JSONSerialization.data(withJSONObject: value, options: .sortedKeys)
        r.record("text", String(decoding: data, as: UTF8.self))
        r.record("byteCount", data.count)
    } catch {
        r.record("error", describe(error))
    }
}
