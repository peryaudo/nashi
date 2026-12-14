// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class W12ManualAdmissionHolder_attributed_string: NSObject, NSSecureCoding {
    static var supportsSecureCoding: Bool { true }
    let member: NSAttributedString?

    init(member: NSAttributedString) {
        self.member = member
    }

    required init?(coder: NSCoder) {
        member = coder.decodeObject(of: [NSMutableAttributedString.self], forKey: "member") as? NSAttributedString
    }

    func encode(with coder: NSCoder) {
        coder.encode(member, forKey: "member")
    }
}

func probe_Foundation_NSAttributedString_w12_admission_scope_manual_nested_attributed_string(_ r: Recorder) {
    let member = NSAttributedString(string: "maple", attributes: [NSAttributedString.Key("w.k"): 17])
    let original = W12ManualAdmissionHolder_attributed_string(member: member)
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        let reader = try NSKeyedUnarchiver(forReadingFrom: data)
        reader.requiresSecureCoding = true
        reader.decodingFailurePolicy = .setErrorAndReturn
        let decoded = reader.decodeObject(of: [W12ManualAdmissionHolder_attributed_string.self], forKey: NSKeyedArchiveRootObjectKey) as? W12ManualAdmissionHolder_attributed_string

        reader.finishDecoding()
        let error = reader.error as NSError?
        r.record("decoded", decoded != nil)
        r.record("error_domain", error?.domain)
        r.record("error_code", error?.code)
        r.record("member_decoded", decoded?.member != nil)
        r.record("member_mutable", decoded?.member?.isKind(of: NSMutableAttributedString.self))
        r.record("member_equal", decoded?.member?.isEqual(member))
    } catch {
        let error = error as NSError
        r.record("status", "error")
        r.record("domain", error.domain)
        r.record("code", error.code)
    }
}
