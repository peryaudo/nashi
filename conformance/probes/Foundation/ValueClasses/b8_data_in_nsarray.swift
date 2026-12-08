// SPDX-License-Identifier: Apache-2.0
// B8: [d] as NSArray of a Data: the element is NSData, and its bytes.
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

func probe_Foundation_ValueClasses_b8_data_in_nsarray(_ r: Recorder) {
    let a = [Data([1, 2])] as NSArray
    r.record("is_nsdata", a.object(at: 0) is NSData)
    r.record("bytes", (a.object(at: 0) as? NSData).map { bytes($0) })
}
