// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_w12_attributed_mutable_result_other(_ r: Recorder) {
    let original = NSAttributedString(string: "willow", attributes: [NSAttributedString.Key("w.k"): 9])
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        let decoded: NSMutableAttributedString? = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSMutableAttributedString.self, from: data)
        guard let decoded else {
            r.record("status", "nil")
            return
        }
        r.record("status", "decoded")
        let object: NSObject = decoded
        r.record("base", object.isKind(of: NSAttributedString.self))
        r.record("mutable", object.isKind(of: NSMutableAttributedString.self))
        r.record("equal", object.isEqual(original))
    } catch {
        let error = error as NSError
        r.record("status", "error")
        r.record("domain", error.domain)
        r.record("code", error.code)
    }
}
