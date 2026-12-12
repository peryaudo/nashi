// SPDX-License-Identifier: Apache-2.0
// C4/D5: init(bytesNoCopy:length:freeWhenDone: true) on NSMutableData of 3 bytes, then append of 2 bytes: length and bytes.
import Foundation
import ProbeKit

private func bytes(_ d: NSData) -> [Int] {
    let n = d.length
    if n == 0 { return [] }
    var buf = [UInt8](repeating: 0, count: n)
    buf.withUnsafeMutableBytes { d.getBytes($0.baseAddress!, length: n) }
    return buf.map { Int($0) }
}

func probe_Foundation_ValueClasses_c4_free_when_done_true_mutable_append(_ r: Recorder) {
    let p = malloc(3)!
    let b = p.bindMemory(to: UInt8.self, capacity: 3)
    for i in 0..<3 { b[i] = UInt8(i + 1) }
    autoreleasepool {
        let d = NSMutableData(bytesNoCopy: p, length: 3, freeWhenDone: true)
        r.record("length_before", d.length)
        let extra: [UInt8] = [8, 9]
        extra.withUnsafeBytes { d.append($0.baseAddress!, length: 2) }
        r.record("length_after", d.length)
        r.record("bytes", bytes(d))
    }
}
