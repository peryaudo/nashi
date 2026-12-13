// SPDX-License-Identifier: Apache-2.0
// S11: requiresSecureCoding after a keyed read on an unarchiver from init(forReadingFrom:);
// one step short of s11_g.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_s11_f_read_flag(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.encode(Int(1), forKey: "x")
    archiver.finishEncoding()
    guard let u = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) else {
        r.record("opened", false)
        return
    }
    r.record("value", u.decodeInteger(forKey: "x"))
    r.record("after", u.requiresSecureCoding)
}
