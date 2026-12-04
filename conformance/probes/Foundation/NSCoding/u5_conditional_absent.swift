// SPDX-License-Identifier: Apache-2.0
// U5: a sequential encodeConditionalObject(_:) of an object not encoded elsewhere, then
// decodeObject(): nil or the object.
import Foundation
import ProbeKit

/// An unarchiver from init(forReadingFrom:), or nil if it threw.
private func reader(_ data: Data) -> NSKeyedUnarchiver? {
    try? NSKeyedUnarchiver(forReadingFrom: data)
}

func probe_Foundation_NSCoding_u5_conditional_absent(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    let d = NSMutableString(string: "alone")
    archiver.encodeConditionalObject(d)
    archiver.encode(NSString(string: "after") as Any?)
    archiver.finishEncoding()
    let data = archiver.encodedData
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    let first = u.decodeObject()
    let second = u.decodeObject()
    r.record("first", (first as? NSString).map { $0 as String })
    r.record("second", (second as? NSString).map { $0 as String })
}
