// SPDX-License-Identifier: Apache-2.0
// U4: append through the returned mutable array.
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

func probe_Foundation_JSONSerialization_mutable_array_append(_ r: Recorder) {
    do {
        let object = try JSONSerialization.jsonObject(with: Data("[1]".utf8), options: .mutableContainers)
        if let array = object as? NSMutableArray {
            array.add(2)
            r.record("afterAppend", array)
        } else {
            r.record("mutable", false)
        }
    } catch {
        r.record("error", describe(error))
    }
}
