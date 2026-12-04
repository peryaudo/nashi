// SPDX-License-Identifier: Apache-2.0
// U5: encodeRootObject, encodeBycopyObject, encodeByrefObject and encodeConditionalObject (the
// last also encoded before), then decodeObject() four times.
import Foundation
import ProbeKit

/// An unarchiver from init(forReadingFrom:), or nil if it threw.
private func reader(_ data: Data) -> NSKeyedUnarchiver? {
    try? NSKeyedUnarchiver(forReadingFrom: data)
}

func probe_Foundation_NSCoding_u5_object_encoders(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    let a = NSString(string: "root")
    let b = NSString(string: "bycopy")
    let c = NSString(string: "byref")
    let d = NSMutableString(string: "conditional")
    archiver.encode(d as Any?)
    archiver.encodeRootObject(a)
    archiver.encodeBycopyObject(b)
    archiver.encodeByrefObject(c)
    archiver.encodeConditionalObject(d)
    archiver.finishEncoding()
    let data = archiver.encodedData
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    var out: [String?] = []
    for _ in 0..<5 { out.append((u.decodeObject() as? NSString).map { $0 as String }) }
    r.record("decoded", out)
}
