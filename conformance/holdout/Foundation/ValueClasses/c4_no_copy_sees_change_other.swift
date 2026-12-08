// SPDX-License-Identifier: Apache-2.0
// C4: init(bytesNoCopy:length:freeWhenDone: false) on NSData of 6 bytes, byte 5 of the buffer then changed: the object's bytes.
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

func probe_Foundation_ValueClasses_c4_no_copy_sees_change_other(_ r: Recorder) {
    let p = malloc(6)!
    let b = p.bindMemory(to: UInt8.self, capacity: 6)
    for i in 0..<6 { b[i] = UInt8(i + 1) }
    var seen: [Int] = []
    autoreleasepool {
        let d = NSData(bytesNoCopy: p, length: 6, freeWhenDone: false)
        b[5] = 0x99
        seen = bytes(d)
    }
    free(p)
    r.record("bytes", seen)
}
