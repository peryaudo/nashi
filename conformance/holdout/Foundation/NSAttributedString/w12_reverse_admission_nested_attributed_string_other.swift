// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_w12_reverse_admission_nested_attributed_string_other(_ r: Recorder) {
    let member = NSAttributedString(string: "alder", attributes: [NSAttributedString.Key("w.k"): 31])
    let original = NSArray(object: member)
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        let decoded = try NSKeyedUnarchiver.unarchivedObject(
            ofClasses: [NSArray.self, NSMutableAttributedString.self], from: data
        )
        guard let decoded else {
            r.record("status", "nil")
            return
        }
        r.record("status", "decoded")
        guard let array = decoded as? NSArray else {
            r.record("array", false)
            return
        }
        r.record("array", true)
        r.record("count", array.count)
        guard array.count > 0 else { return }
        let value = array.object(at: 0) as? NSAttributedString
        r.record("member", value != nil)
        r.record("member_mutable", value?.isKind(of: NSMutableAttributedString.self))
        r.record("member_equal", value?.isEqual(to: member))
    } catch {
        let error = error as NSError
        r.record("status", "error")
        r.record("domain", error.domain)
        r.record("code", error.code)
    }
}
