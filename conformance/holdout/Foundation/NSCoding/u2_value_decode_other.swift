// SPDX-License-Identifier: Apache-2.0
// U2: as the public probe u2_value_decode, with an Int32 -7 ("i") and a Double -1.25
// ("d"): decodeValue(ofObjCType:at:size:) of each, in order. May end the process.
import Foundation
import ProbeKit

/// An unarchiver from init(forReadingFrom:), or nil if it threw.
private func reader(_ data: Data) -> NSKeyedUnarchiver? {
    try? NSKeyedUnarchiver(forReadingFrom: data)
}

func probe_Foundation_NSCoding_u2_value_decode_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    var i: Int32 = -7
    var d: Double = -1.25
    archiver.encodeValue(ofObjCType: "i", at: &i)
    archiver.encodeValue(ofObjCType: "d", at: &d)
    archiver.finishEncoding()
    let data = archiver.encodedData
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    var readI: Int32 = 0
    var readD: Double = 0
    u.decodeValue(ofObjCType: "i", at: &readI, size: MemoryLayout<Int32>.size)
    u.decodeValue(ofObjCType: "d", at: &readD, size: MemoryLayout<Double>.size)
    r.record("i", readI)
    r.record("d", readD)
}
