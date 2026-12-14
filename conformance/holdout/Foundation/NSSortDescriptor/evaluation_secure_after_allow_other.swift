// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_evaluation_secure_after_allow_other(_ r: Recorder) {
    let original = NSSortDescriptor(key: "self", ascending: true)
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSSortDescriptor.self, from: data)
        guard let decoded else {
            r.record("decoded", false)
            return
        }
        decoded.allowEvaluation()
        let ordered = NSArray(array: [7, 4, 8, 2]).sortedArray(using: [decoded])
        r.record("order", ordered.map { ($0 as! NSNumber).intValue })
    } catch let error as NSError {
        r.record("error_domain", error.domain)
        r.record("error_code", error.code)
    }
}
