// SPDX-License-Identifier: Apache-2.0
// S11: requiresSecureCoding assigned the value it already has (true) before the first keyed
// read on an unarchiver from init(forReadingFrom:), then the read and the flag.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_s11_m_true_then_read(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.encode(Int(1), forKey: "x")
    archiver.finishEncoding()
    guard let u = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) else {
        r.record("opened", false)
        return
    }
    u.requiresSecureCoding = true
    r.record("value", u.decodeInteger(forKey: "x"))
    r.record("after", u.requiresSecureCoding)
}
