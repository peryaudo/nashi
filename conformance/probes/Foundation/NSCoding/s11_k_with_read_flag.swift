// SPDX-License-Identifier: Apache-2.0
// S11: requiresSecureCoding after a keyed read on an unarchiver from init(forReadingWith:),
// with no assignment.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_s11_k_with_read_flag(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.encode(Int(1), forKey: "x")
    archiver.finishEncoding()
    let u = NSKeyedUnarchiver(forReadingWith: archiver.encodedData)
    r.record("value", u.decodeInteger(forKey: "x"))
    r.record("after", u.requiresSecureCoding)
}
