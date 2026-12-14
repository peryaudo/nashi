// SPDX-License-Identifier: Apache-2.0
// Interaction between documented option flags.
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

func probe_Foundation_JSONSerialization_pretty_fragments(_ r: Recorder) {
    do {
        let data = try JSONSerialization.data(
            withJSONObject: "a/b", options: [.fragmentsAllowed, .prettyPrinted]
        )
        r.record("text", String(decoding: data, as: UTF8.self))
    } catch {
        r.record("error", describe(error))
    }
}
