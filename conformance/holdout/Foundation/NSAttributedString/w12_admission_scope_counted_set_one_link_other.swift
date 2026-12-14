// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_w12_admission_scope_counted_set_one_link_other(_ r: Recorder) {
    let original = NSMutableSet(array: ["tamarack", 29])
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSCountedSet.self], from: data)
        guard let decoded else {
            r.record("status", "nil")
            return
        }
        let set = decoded as? NSSet
        r.record("status", "decoded")
        r.record("set", set != nil)
        r.record("mutable", set?.isKind(of: NSMutableSet.self))
        r.record("counted", set?.isKind(of: NSCountedSet.self))
        r.record("equal", set?.isEqual(original))
    } catch {
        let error = error as NSError
        r.record("status", "error")
        r.record("domain", error.domain)
        r.record("code", error.code)
    }
}
