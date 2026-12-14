// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_w12_admission_scope_manual_root_attributed_string_other(_ r: Recorder) {
    let original = NSAttributedString(string: "tamarack", attributes: [NSAttributedString.Key("w.k"): 29])
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        let reader = try NSKeyedUnarchiver(forReadingFrom: data)
        reader.requiresSecureCoding = true
        reader.decodingFailurePolicy = .setErrorAndReturn
        let decoded = reader.decodeObject(of: [NSMutableAttributedString.self], forKey: NSKeyedArchiveRootObjectKey) as? NSAttributedString

        reader.finishDecoding()
        let error = reader.error as NSError?
        r.record("decoded", decoded != nil)
        r.record("error_domain", error?.domain)
        r.record("error_code", error?.code)
        r.record("mutable", decoded?.isKind(of: NSMutableAttributedString.self))
        r.record("equal", decoded?.isEqual(original))
    } catch {
        let error = error as NSError
        r.record("status", "error")
        r.record("domain", error.domain)
        r.record("code", error.code)
    }
}
