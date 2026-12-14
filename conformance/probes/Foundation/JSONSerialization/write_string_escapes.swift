// SPDX-License-Identifier: Apache-2.0
// U21: escape spelling for punctuation and non-ASCII scalars.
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

func probe_Foundation_JSONSerialization_write_string_escapes(_ r: Recorder) {
    do {
        let data = try JSONSerialization.data(withJSONObject: ["/", "\"", "\\", "\u{007F}", "\u{2028}", "é", "😀"], options: [])
        r.record("text", String(decoding: data, as: UTF8.self))
        r.record("byteCount", data.count)
    } catch {
        r.record("error", describe(error))
    }
}
