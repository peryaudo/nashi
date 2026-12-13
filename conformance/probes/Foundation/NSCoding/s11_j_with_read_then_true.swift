// SPDX-License-Identifier: Apache-2.0
// S11: requiresSecureCoding set to true after a keyed read on an unarchiver from
// init(forReadingWith:), read back. May end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_s11_j_with_read_then_true(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.encode(Int(1), forKey: "x")
    archiver.finishEncoding()
    let u = NSKeyedUnarchiver(forReadingWith: archiver.encodedData)
    r.record("value", u.decodeInteger(forKey: "x"))
    u.requiresSecureCoding = true
    r.record("after", u.requiresSecureCoding)
}
