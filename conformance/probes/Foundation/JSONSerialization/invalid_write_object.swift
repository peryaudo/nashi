// SPDX-License-Identifier: Apache-2.0
// U28: writing an array with an unsupported custom object.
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

private final class JSONObjectFixture: NSObject {}

func probe_Foundation_JSONSerialization_invalid_write_object(_ r: Recorder) {
    do {
        let data = try JSONSerialization.data(withJSONObject: [JSONObjectFixture()])
        r.record("text", String(decoding: data, as: UTF8.self))
    } catch {
        r.record("error", describe(error))
    }
}
