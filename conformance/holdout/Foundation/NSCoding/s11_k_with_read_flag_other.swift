// SPDX-License-Identifier: Apache-2.0
// S11: as the public probe s11_k_with_read_flag, with a string.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_s11_k_with_read_flag_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.encode(NSString(string: "s"), forKey: "s")
    archiver.finishEncoding()
    let u = NSKeyedUnarchiver(forReadingWith: archiver.encodedData)
    let value = u.decodeObject(forKey: "s") as? NSString
    r.record("value", value.map { $0 as String })
    r.record("after", u.requiresSecureCoding)
}
