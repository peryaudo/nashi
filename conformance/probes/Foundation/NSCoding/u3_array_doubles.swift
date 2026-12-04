// SPDX-License-Identifier: Apache-2.0
// U3: encodeArray(ofObjCType: "d", count: 2, at:) of two Doubles and
// decodeArray(ofObjCType:count:at:): the values. May end the process.
import Foundation
import ProbeKit

/// An unarchiver from init(forReadingFrom:), or nil if it threw.
private func reader(_ data: Data) -> NSKeyedUnarchiver? {
    try? NSKeyedUnarchiver(forReadingFrom: data)
}

func probe_Foundation_NSCoding_u3_array_doubles(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    let values: [Double] = [0.5, -2.25]
    archiver.encodeArray(ofObjCType: "d", count: 12, at: values)
    archiver.finishEncoding()
    guard let u = reader(archiver.encodedData) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    var out = [Double](repeating: 0, count: 12)
    u.decodeArray(ofObjCType: "d", count: 12, at: &out)
    r.record("values", out)
}
