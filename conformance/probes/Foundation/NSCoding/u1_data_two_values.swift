// SPDX-License-Identifier: Apache-2.0
// U1: two sequential encode(_:) of Data (empty, then [1, 2, 3]) and decodeData() twice: the bytes.
// May end the process.
import Foundation
import ProbeKit

/// An unarchiver from init(forReadingFrom:), or nil if it threw.
private func reader(_ data: Data) -> NSKeyedUnarchiver? {
    try? NSKeyedUnarchiver(forReadingFrom: data)
}

func probe_Foundation_NSCoding_u1_data_two_values(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.encode(Data())
    archiver.encode(Data([1, 2, 3]))
    archiver.finishEncoding()
    guard let u = reader(archiver.encodedData) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    let first = u.decodeData()
    let second = u.decodeData()
    r.record("first", first.map { Array($0).map { Int($0) } })
    r.record("second", second.map { Array($0).map { Int($0) } })
}
