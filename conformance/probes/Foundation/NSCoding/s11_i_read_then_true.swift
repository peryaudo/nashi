// SPDX-License-Identifier: Apache-2.0
// S11: requiresSecureCoding assigned the value it already has (true) after a keyed read on an
// unarchiver from init(forReadingFrom:), read back. May end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_s11_i_read_then_true(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.encode(Int(1), forKey: "x")
    archiver.finishEncoding()
    guard let u = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) else {
        r.record("opened", false)
        return
    }
    r.record("value", u.decodeInteger(forKey: "x"))
    u.requiresSecureCoding = true
    r.record("after", u.requiresSecureCoding)
}
