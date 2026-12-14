// SPDX-License-Identifier: Apache-2.0
// Reading behavior on a second input.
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

func probe_Foundation_JSONSerialization_h_null_identity(_ r: Recorder) {
    do {
        let object = try JSONSerialization.jsonObject(with: Data("[0,null]".utf8), options: [])
        let parsed = (object as? NSArray)?.lastObject as? NSNull
        let null = NSNull()
        r.record("isNull", parsed != nil)
        r.record("identity", parsed === null)
    } catch {
        r.record("error", describe(error))
    }
}
