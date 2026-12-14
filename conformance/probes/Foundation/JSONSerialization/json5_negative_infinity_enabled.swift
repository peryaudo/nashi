// SPDX-License-Identifier: Apache-2.0
// U16: acceptance and value of a JSON5 feature.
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

func probe_Foundation_JSONSerialization_json5_negative_infinity_enabled(_ r: Recorder) {
    do {
        let object = try JSONSerialization.jsonObject(with: Data("[-Infinity]".utf8), options: .json5Allowed)
        let number = (object as? [NSNumber])?.first
        r.record("number", number.map { String($0.doubleValue) })
    } catch {
        r.record("error", describe(error))
    }
}
