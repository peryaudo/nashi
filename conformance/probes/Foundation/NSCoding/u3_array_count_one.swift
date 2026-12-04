// SPDX-License-Identifier: Apache-2.0
// U3: encodeArray(ofObjCType: "i", count: 1, at:) of [5] then an NSString, and decodeArray with
// count 1 then decodeObject(): the value and whether the string follows. The nearest count to
// 0, with which encodeArray ended the process.
import Foundation
import ProbeKit

/// An unarchiver from init(forReadingFrom:), or nil if it threw.
private func reader(_ data: Data) -> NSKeyedUnarchiver? {
    try? NSKeyedUnarchiver(forReadingFrom: data)
}

func probe_Foundation_NSCoding_u3_array_count_one(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    let values: [Int32] = [5]
    archiver.encodeArray(ofObjCType: "i", count: 1, at: values)
    archiver.encode(NSString(string: "after") as Any?)
    archiver.finishEncoding()
    guard let u = reader(archiver.encodedData) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    var out: [Int32] = [99]
    u.decodeArray(ofObjCType: "i", count: 1, at: &out)
    r.record("values", out)
    r.record("after", (u.decodeObject() as? NSString).map { $0 as String })
}
