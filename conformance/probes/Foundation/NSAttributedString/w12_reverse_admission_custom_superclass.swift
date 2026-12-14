// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

class W12AdmissionBase: NSObject, NSSecureCoding {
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

final class W12AdmissionChild: W12AdmissionBase {}

func probe_Foundation_NSAttributedString_w12_reverse_admission_custom_superclass(_ r: Recorder) {
    let original = W12AdmissionBase(payload: 17)
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [W12AdmissionChild.self], from: data)
        guard let decoded else {
            r.record("status", "nil")
            return
        }
        r.record("status", "decoded")
        r.record("subclass", decoded is W12AdmissionChild)
        r.record("payload", (decoded as? W12AdmissionBase)?.payload)
    } catch {
        let error = error as NSError
        r.record("status", "error")
        r.record("domain", error.domain)
        r.record("code", error.code)
    }
}
