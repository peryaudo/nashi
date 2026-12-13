// SPDX-License-Identifier: Apache-2.0
// S11: requiresSecureCoding set to false on a fresh unarchiver from init(forReadingFrom:),
// read back.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_s11_a_false_fresh_flag(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.encode(Int(1), forKey: "x")
    archiver.finishEncoding()
    guard let u = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) else {
        r.record("opened", false)
        return
    }
    u.requiresSecureCoding = false
    r.record("after", u.requiresSecureCoding)
}
