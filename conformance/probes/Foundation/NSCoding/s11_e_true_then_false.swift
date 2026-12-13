// SPDX-License-Identifier: Apache-2.0
// S11: requiresSecureCoding set to true and then to false on an unarchiver from
// init(forReadingFrom:), read back. May end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_s11_e_true_then_false(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.encode(Int(1), forKey: "x")
    archiver.finishEncoding()
    guard let u = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) else {
        r.record("opened", false)
        return
    }
    u.requiresSecureCoding = true
    u.requiresSecureCoding = false
    r.record("after", u.requiresSecureCoding)
}
