// SPDX-License-Identifier: Apache-2.0
// U5: one NSMutableString through encodeRootObject, encodeBycopyObject and encodeByrefObject on a
// keyed archiver, then decodeObject() three times: the strings, and whether the three are ===.
import Foundation
import ProbeKit

/// An unarchiver from init(forReadingFrom:), or nil if it threw.
private func reader(_ data: Data) -> NSKeyedUnarchiver? {
    try? NSKeyedUnarchiver(forReadingFrom: data)
}

func probe_Foundation_NSCoding_u5_forwarders_identity(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    let shared = NSMutableString(string: "one")
    archiver.encodeRootObject(shared)
    archiver.encodeBycopyObject(shared)
    archiver.encodeByrefObject(shared)
    archiver.finishEncoding()
    guard let u = reader(archiver.encodedData) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    let objects = (0..<3).map { _ in u.decodeObject() as AnyObject? }
    r.record("strings", objects.map { ($0 as? NSString).map { $0 as String } })
    r.record("identical", objects[0] != nil && objects[0] === objects[1] && objects[1] === objects[2])
}
