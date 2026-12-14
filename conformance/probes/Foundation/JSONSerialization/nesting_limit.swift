// SPDX-License-Identifier: Apache-2.0
// U13: first rejected array depth in the bounded search range.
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

private func failure(at depth: Int) -> Error? {
    let text = String(repeating: "[", count: depth) + "0" + String(repeating: "]", count: depth)
    do {
        _ = try JSONSerialization.jsonObject(with: Data(text.utf8))
        return nil
    } catch {
        return error
    }
}

func probe_Foundation_JSONSerialization_nesting_limit(_ r: Recorder) {
    var low = 1
    var high = 10_001
    while low < high {
        let depth = low + (high - low) / 2
        if failure(at: depth) == nil {
            low = depth + 1
        } else {
            high = depth
        }
    }
    r.record("firstRejectedDepth", low <= 10_000 ? low : nil)
    if low <= 10_000, let failure = failure(at: low) {
        r.record("error", describe(failure))
    }
}
