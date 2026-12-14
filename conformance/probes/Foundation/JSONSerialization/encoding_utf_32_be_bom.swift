// SPDX-License-Identifier: Apache-2.0
// U14: reading an array from explicitly encoded bytes.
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

func probe_Foundation_JSONSerialization_encoding_utf_32_be_bom(_ r: Recorder) {
    do {
        let object = try JSONSerialization.jsonObject(with: Data([0x00, 0x00, 0xFE, 0xFF, 0x00, 0x00, 0x00, 0x5B, 0x00, 0x00, 0x00, 0x31, 0x00, 0x00, 0x00, 0x5D]), options: [])
        r.record("value", object)
    } catch {
        r.record("error", describe(error))
    }
}
