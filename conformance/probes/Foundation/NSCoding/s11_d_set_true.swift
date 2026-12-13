// SPDX-License-Identifier: Apache-2.0
// S11: requiresSecureCoding set to true on a fresh unarchiver from init(forReadingFrom:),
// read back; one step short of s11_e.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_s11_d_set_true(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.encode(Int(1), forKey: "x")
    archiver.finishEncoding()
    guard let u = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) else {
        r.record("opened", false)
        return
    }
    u.requiresSecureCoding = true
    r.record("after", u.requiresSecureCoding)
}
