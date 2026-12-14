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

func probe_Foundation_JSONSerialization_h_assumed_dictionary(_ r: Recorder) {
    do {
        let object = try JSONSerialization.jsonObject(with: Data("\"name\":\"Oak\"".utf8), options: .topLevelDictionaryAssumed)
        r.record("value", object)
    } catch {
        r.record("error", describe(error))
    }
}
