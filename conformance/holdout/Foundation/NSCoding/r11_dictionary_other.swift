// SPDX-License-Identifier: Apache-2.0
// R11: as the public probe r11_dictionary, with ["z": 9] and the class form
// unarchivedDictionary(keysOfClasses:objectsOfClasses:).
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_r11_dictionary_other(_ r: Recorder) {
    let root: Any = ["z": 9]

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
        result = try NSKeyedUnarchiver.unarchivedDictionary(keysOfClasses: [NSString.self] as [AnyClass], objectsOfClasses: [NSNumber.self] as [AnyClass], from: data)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))

    let dictionary = result as? [AnyHashable: Any]
    r.record("keys", dictionary.map { $0.keys.compactMap { $0.base as? String }.sorted() })
    r.record("z", (dictionary?["z"] as? NSNumber)?.intValue)
}
