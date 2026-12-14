// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_evaluation_insecure_without_allow_other(_ r: Recorder) {
    let original = NSSortDescriptor(key: "self", ascending: true)
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: false)
        let unarchiver = try NSKeyedUnarchiver(forReadingFrom: data)
        unarchiver.requiresSecureCoding = false
        let decoded = unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? NSSortDescriptor
        unarchiver.finishDecoding()
        guard let decoded else {
            r.record("decoded", false)
            return
        }
        let ordered = NSArray(array: [7, 4, 8, 2]).sortedArray(using: [decoded])
        r.record("order", ordered.map { ($0 as! NSNumber).intValue })
    } catch let error as NSError {
        r.record("error_domain", error.domain)
        r.record("error_code", error.code)
    }
}
