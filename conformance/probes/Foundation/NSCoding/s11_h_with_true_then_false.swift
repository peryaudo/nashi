// SPDX-License-Identifier: Apache-2.0
// S11: requiresSecureCoding set to true and then to false on an unarchiver from
// init(forReadingWith:), read back; s6_set_secure is one step short. May end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_s11_h_with_true_then_false(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.encode(Int(1), forKey: "x")
    archiver.finishEncoding()
    let u = NSKeyedUnarchiver(forReadingWith: archiver.encodedData)
    u.requiresSecureCoding = true
    u.requiresSecureCoding = false
    r.record("after", u.requiresSecureCoding)
}
