// SPDX-License-Identifier: Apache-2.0
// C4: init(bytesNoCopy:length:freeWhenDone: false) on NSData of 4 bytes, byte 0 of the buffer then changed: the object's bytes.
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

func probe_Foundation_ValueClasses_c4_no_copy_sees_change(_ r: Recorder) {
    let p = malloc(4)!
    let b = p.bindMemory(to: UInt8.self, capacity: 4)
    for i in 0..<4 { b[i] = UInt8(i + 1) }
    var seen: [Int] = []
    autoreleasepool {
        let d = NSData(bytesNoCopy: p, length: 4, freeWhenDone: false)
        b[0] = 0x99
        seen = bytes(d)
    }
    free(p)
    r.record("bytes", seen)
}
