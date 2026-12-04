// SPDX-License-Identifier: Apache-2.0
// R11: ["a": 1, "b": 2] bridged, read with unarchivedDictionary(ofKeyClass: NSString.self,
// objectClass: NSNumber.self): sorted keys and values.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_r11_dictionary(_ r: Recorder) {
    let root: Any = ["a": 1, "b": 2]

    var archived = false
    var data = Data()
    do {
        data = try NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: true)
        archived = true
    } catch {
        r.record("archive_error", errorInfo(error))
    }
    r.record("archived", archived)
    var threw = false
    var caught: (any Error)? = nil
    var result: Any? = nil
    do {
        result = try NSKeyedUnarchiver.unarchivedDictionary(ofKeyClass: NSString.self, objectClass: NSNumber.self, from: data)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))

    let dictionary = result as? [NSString: NSNumber]
    r.record("keys", dictionary.map { $0.keys.map { $0 as String }.sorted() })
    r.record("values", dictionary.map { d in d.keys.sorted { ($0 as String) < ($1 as String) }.map { d[$0]!.intValue } })
}
