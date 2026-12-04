// SPDX-License-Identifier: Apache-2.0
// R11: ["a": 1, "b": "c"] read with unarchivedDictionary(keysOfClasses: [NSString.self],
// objectsOfClasses: [NSNumber.self, NSString.self]): the entries.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_r11_dictionary_classes(_ r: Recorder) {
    let data = (try? NSKeyedArchiver.archivedData(withRootObject: ["a": 1, "b": "c"] as NSDictionary, requiringSecureCoding: true)) ?? Data()
    var threw = false
    var result: [AnyHashable: Any]? = nil
    do {
        result = try NSKeyedUnarchiver.unarchivedDictionary(keysOfClasses: [NSString.self] as [AnyClass], objectsOfClasses: [NSNumber.self, NSString.self] as [AnyClass], from: data)
    } catch {
        threw = true
    }
    r.record("threw", threw)
    var described: [String: String] = [:]
    for (key, value) in result ?? [:] {
        let text = (key.base as? String) ?? "other key"
        if let s = value as? NSString { described[text] = "string " + (s as String) }
        else if let n = value as? NSNumber { described[text] = "number \(n.intValue)" }
        else { described[text] = "other" }
    }
    r.record("entries", described)
}
