// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_w12_reverse_admission_data_other(_ r: Recorder) {
    let original = NSData(data: Data([57, 0, 31]))
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSMutableData.self], from: data)
        guard let decoded else {
            r.record("status", "nil")
            return
        }
        r.record("status", "decoded")
        let object = decoded as? NSObject
        r.record("base", object?.isKind(of: NSData.self))
        r.record("mutable", object?.isKind(of: NSMutableData.self))
        r.record("equal", object?.isEqual(original))
    } catch {
        let error = error as NSError
        r.record("status", "error")
        r.record("domain", error.domain)
        r.record("code", error.code)
    }
}
