// SPDX-License-Identifier: Apache-2.0
// S11: requiresSecureCoding set to true before the first keyed read on an unarchiver from
// init(forReadingWith:), then the read and the flag.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_s11_l_with_true_then_read(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.encode(Int(1), forKey: "x")
    archiver.finishEncoding()
    let u = NSKeyedUnarchiver(forReadingWith: archiver.encodedData)
    u.requiresSecureCoding = true
    r.record("value", u.decodeInteger(forKey: "x"))
    r.record("after", u.requiresSecureCoding)
}
