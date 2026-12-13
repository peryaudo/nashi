// SPDX-License-Identifier: Apache-2.0
// P12: encodeCInt/decodeCInt through a receiver typed NSCoder (from_int64). May end the process.
import Foundation
import ProbeKit

/// An unarchiver from init(forReadingFrom:), or nil if it threw.
private func reader(_ data: Data) -> NSKeyedUnarchiver? {
    try? NSKeyedUnarchiver(forReadingFrom: data)
}

func probe_Foundation_NSCoding_p12_cint_from_int64(_ r: Recorder) {
    let a = NSKeyedArchiver(requiringSecureCoding: true)
    let c: NSCoder = a
    a.encode(Int64(5), forKey: "c")
    a.finishEncoding()
    guard let u = reader(a.encodedData) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    let d: NSCoder = u
    r.record("value", d.decodeCInt(forKey: "c"))
}
