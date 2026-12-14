// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_secure_archive_comparator(_ r: Recorder) {
    let original = NSSortDescriptor(key: "self", ascending: true, comparator: { ($0 as! NSNumber).compare($1 as! NSNumber) })
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSSortDescriptor.self, from: data)
        r.record("decoded", decoded != nil)
        guard let decoded else { return }
        r.record("key", decoded.key)
        r.record("ascending", decoded.ascending)
        r.record("selector", decoded.selector.map(NSStringFromSelector))
        r.record("has_key_path", decoded.keyPath != nil)
        r.record("equal", decoded.isEqual(original))
    } catch let error as NSError {
        r.record("error_domain", error.domain)
        r.record("error_code", error.code)
    }
}
