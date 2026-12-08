// SPDX-License-Identifier: Apache-2.0
// B8: a [String: Any] holding a Data and a Date cast to NSDictionary, read back with as? NSData and as? NSDate.
import Foundation
import ProbeKit

/// The bytes of a data object as integers, read with getBytes(_:length:) into a buffer of the probe.
private func bytes(_ d: NSData) -> [Int] {
    let n = d.length
    if n == 0 { return [] }
    var buf = [UInt8](repeating: 0, count: n)
    buf.withUnsafeMutableBytes { d.getBytes($0.baseAddress!, length: n) }
    return buf.map { Int($0) }
}

func probe_Foundation_ValueClasses_b8_dictionary(_ r: Recorder) {
    let dict: [String: Any] = ["d": Data([5, 6]), "t": Date(timeIntervalSinceReferenceDate: 7)]
    let n = dict as NSDictionary
    r.record("data", (n.object(forKey: "d") as? NSData).map { bytes($0) })
    r.record("date", (n.object(forKey: "t") as? NSDate)?.timeIntervalSinceReferenceDate)
}
