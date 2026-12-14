// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_w12_reverse_admission_dictionary_other(_ r: Recorder) {
    let original = NSDictionary(dictionary: ["alder": 31])
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSMutableDictionary.self], from: data)
        guard let decoded else {
            r.record("status", "nil")
            return
        }
        r.record("status", "decoded")
        let object = decoded as? NSObject
        r.record("base", object?.isKind(of: NSDictionary.self))
        r.record("mutable", object?.isKind(of: NSMutableDictionary.self))
        r.record("equal", object?.isEqual(original))
    } catch {
        let error = error as NSError
        r.record("status", "error")
        r.record("domain", error.domain)
        r.record("code", error.code)
    }
}
