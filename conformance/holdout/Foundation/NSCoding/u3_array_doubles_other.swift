// SPDX-License-Identifier: Apache-2.0
// U3: encodeArray/decodeArray with type code d of doubles. May end the process.
// Holdout twin: other inputs.
import Foundation
import ProbeKit

/// An unarchiver from init(forReadingFrom:), or nil if it threw.
private func reader(_ data: Data) -> NSKeyedUnarchiver? {
    try? NSKeyedUnarchiver(forReadingFrom: data)
}

func probe_Foundation_NSCoding_u3_array_doubles_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    let values: [Double] = [-0.25, 1e300]
    archiver.encodeArray(ofObjCType: "d", count: 2, at: values)
    archiver.finishEncoding()
    guard let u = reader(archiver.encodedData) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    var out: [Double] = [Double](repeating: 0, count: 2)
    u.decodeArray(ofObjCType: "d", count: 2, at: &out)
    r.record("values", out)
    r.record("bit_equal", out.map { $0.bitPattern } == values.map { $0.bitPattern })
}
