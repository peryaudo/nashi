// SPDX-License-Identifier: Apache-2.0
// U3: as the public probe u3_array_round_trip, with the two values [-1, 100]. May end the process.
import Foundation
import ProbeKit

/// An unarchiver from init(forReadingFrom:), or nil if it threw.
private func reader(_ data: Data) -> NSKeyedUnarchiver? {
    try? NSKeyedUnarchiver(forReadingFrom: data)
}

func probe_Foundation_NSCoding_u3_array_round_trip_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    let values: [Int32] = [-1, 100]
    archiver.encodeArray(ofObjCType: "i", count: 2, at: values)
    archiver.finishEncoding()
    let data = archiver.encodedData
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    var out: [Int32] = [0, 0]
    u.decodeArray(ofObjCType: "i", count: 2, at: &out)
    r.record("values", out)
}
