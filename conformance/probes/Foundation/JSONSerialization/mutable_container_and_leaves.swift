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

func probe_Foundation_JSONSerialization_mutable_container_and_leaves(_ r: Recorder) {
    do {
        let object = try JSONSerialization.jsonObject(
            with: Data("[\"leaf\"]".utf8), options: [.mutableContainers, .mutableLeaves]
        )
        r.record("mutableArray", object is NSMutableArray)
        r.record("mutableString", (object as? NSArray)?.firstObject is NSMutableString)
    } catch {
        r.record("error", describe(error))
    }
}
