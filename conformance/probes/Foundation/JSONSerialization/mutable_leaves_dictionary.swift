// SPDX-License-Identifier: Apache-2.0
// U5: returned string classes.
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

func probe_Foundation_JSONSerialization_mutable_leaves_dictionary(_ r: Recorder) {
    do {
        let object = try JSONSerialization.jsonObject(with: Data("{\"a\":\"b\"}".utf8), options: .mutableLeaves)
        let dictionary = object as? NSDictionary
        r.record("mutableKey", dictionary?.keyEnumerator().nextObject() is NSMutableString)
        r.record("mutableValue", dictionary?.object(forKey: "a") is NSMutableString)
    } catch {
        r.record("error", describe(error))
    }
}
