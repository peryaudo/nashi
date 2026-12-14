// SPDX-License-Identifier: Apache-2.0
// U21: serialization and preserved UTF-16 unit of an NSString.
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

func probe_Foundation_JSONSerialization_write_unpaired_surrogate(_ r: Recorder) {
    let codeUnits: [unichar] = [0xD800]
    let string = NSString(characters: codeUnits, length: codeUnits.count)
    r.record("utf16", (0..<string.length).map { string.character(at: $0) })
    do {
        let data = try JSONSerialization.data(withJSONObject: [string], options: [])
        r.record("text", String(decoding: data, as: UTF8.self))
        r.record("byteCount", data.count)
    } catch {
        r.record("error", describe(error))
    }
}
