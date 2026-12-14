// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_evaluation_secure_reversed_after_allow(_ r: Recorder) {
    let original = NSSortDescriptor(key: "self", ascending: true)
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        guard let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSSortDescriptor.self, from: data),
              let reversed = decoded.reversedSortDescriptor as? NSSortDescriptor else {
            r.record("reversed", false)
            return
        }
        reversed.allowEvaluation()
        r.record("comparison", reversed.compare(NSNumber(value: 1), to: NSNumber(value: 2)).rawValue)
    } catch let error as NSError {
        r.record("error_domain", error.domain)
        r.record("error_code", error.code)
    }
}
