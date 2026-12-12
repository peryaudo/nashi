// SPDX-License-Identifier: Apache-2.0
// C4: init(bytesNoCopy:length:) on NSData over a malloc'd buffer of 4 bytes: length and bytes.
import Foundation
import ProbeKit

private func bytes(_ d: NSData) -> [Int] {
    let n = d.length
    if n == 0 { return [] }
    var buf = [UInt8](repeating: 0, count: n)
    buf.withUnsafeMutableBytes { d.getBytes($0.baseAddress!, length: n) }
    return buf.map { Int($0) }
}

func probe_Foundation_ValueClasses_c4_bytes_no_copy_length_4(_ r: Recorder) {
    let p = malloc(4)!
    let b = p.bindMemory(to: UInt8.self, capacity: 4)
    for i in 0..<4 { b[i] = UInt8(i + 10) }
    autoreleasepool {
        let d = NSData(bytesNoCopy: p, length: 4)
        r.record("length", d.length)
        r.record("bytes", bytes(d))
    }
}
