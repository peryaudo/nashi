// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_evaluation_secure_before_compare(_ r: Recorder) {
    let original = NSSortDescriptor(key: "self", ascending: true)
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSSortDescriptor.self, from: data)
        guard let decoded else {
            r.record("decoded", false)
            return
        }
        r.record("comparison", decoded.compare(NSNumber(value: 1), to: NSNumber(value: 2)).rawValue)
    } catch let error as NSError {
        r.record("error_domain", error.domain)
        r.record("error_code", error.code)
    }
}
