// SPDX-License-Identifier: Apache-2.0
// U3: encodeArray(ofObjCType: "i", count: 0, at:) then an NSString, and decodeArray with count 0
// then decodeObject(): whether the string follows. May end the process.
import Foundation
import ProbeKit

/// An unarchiver from init(forReadingFrom:), or nil if it threw.
private func reader(_ data: Data) -> NSKeyedUnarchiver? {
    try? NSKeyedUnarchiver(forReadingFrom: data)
}

func probe_Foundation_NSCoding_u3_array_count_zero(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    let values: [Int32] = [5]
    archiver.encodeArray(ofObjCType: "i", count: 0, at: values)
    archiver.encode(NSString(string: "after") as Any?)
    archiver.finishEncoding()
    guard let u = reader(archiver.encodedData) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    var out: [Int32] = [99]
    u.decodeArray(ofObjCType: "i", count: 0, at: &out)
    r.record("untouched", out)
    r.record("after", (u.decodeObject() as? NSString).map { $0 as String })
}
