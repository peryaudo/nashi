// SPDX-License-Identifier: Apache-2.0
// S11: as the public probe s11_i_read_then_true, with a string read by class. May end the
// process.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_s11_i_read_then_true_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.encode(NSString(string: "s"), forKey: "s")
    archiver.finishEncoding()
    guard let u = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) else {
        r.record("opened", false)
        return
    }
    let value = u.decodeObject(of: NSString.self, forKey: "s")
    r.record("value", value.map { $0 as String })
    u.requiresSecureCoding = true
    r.record("after", u.requiresSecureCoding)
}
