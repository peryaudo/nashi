// SPDX-License-Identifier: Apache-2.0
// U3–U4: returned container classes.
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

func probe_Foundation_JSONSerialization_mutable_nested_array(_ r: Recorder) {
    do {
        let object = try JSONSerialization.jsonObject(with: Data("{\"a\":[]}".utf8), options: .mutableContainers)
        let array = object as? NSArray
        let dictionary = object as? NSDictionary
        r.record("array", array != nil)
        r.record("dictionary", dictionary != nil)
        r.record("mutableArray", object is NSMutableArray)
        r.record("mutableDictionary", object is NSMutableDictionary)
        let child = array?.firstObject ?? dictionary?.object(forKey: "a")
        r.record("nestedMutableArray", child is NSMutableArray)
        r.record("nestedMutableDictionary", child is NSMutableDictionary)
    } catch {
        r.record("error", describe(error))
    }
}
