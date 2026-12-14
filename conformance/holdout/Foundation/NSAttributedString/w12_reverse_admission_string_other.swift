// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_w12_reverse_admission_string_other(_ r: Recorder) {
    let original = NSString(string: "alder")
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSMutableString.self], from: data)
        guard let decoded else {
            r.record("status", "nil")
            return
        }
        r.record("status", "decoded")
        let object = decoded as? NSObject
        r.record("base", object?.isKind(of: NSString.self))
        r.record("mutable", object?.isKind(of: NSMutableString.self))
        r.record("equal", object?.isEqual(original))
    } catch {
        let error = error as NSError
        r.record("status", "error")
        r.record("domain", error.domain)
        r.record("code", error.code)
    }
}
