// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

class W12AdmissionBase_other: NSObject, NSSecureCoding {
    static var supportsSecureCoding: Bool { true }
    let payload: Int

    init(payload: Int) {
        self.payload = payload
    }

    required init?(coder: NSCoder) {
        payload = coder.decodeInteger(forKey: "payload")
    }

    func encode(with coder: NSCoder) {
        coder.encode(payload, forKey: "payload")
    }
}

final class W12AdmissionChild_other: W12AdmissionBase_other {}

func probe_Foundation_NSAttributedString_w12_reverse_admission_custom_superclass_other(_ r: Recorder) {
    let original = W12AdmissionBase_other(payload: 31)
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [W12AdmissionChild_other.self], from: data)
        guard let decoded else {
            r.record("status", "nil")
            return
        }
        r.record("status", "decoded")
        r.record("subclass", decoded is W12AdmissionChild_other)
        r.record("payload", (decoded as? W12AdmissionBase_other)?.payload)
    } catch {
        let error = error as NSError
        r.record("status", "error")
        r.record("domain", error.domain)
        r.record("code", error.code)
    }
}
