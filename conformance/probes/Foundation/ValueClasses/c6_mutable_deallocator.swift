// SPDX-License-Identifier: Apache-2.0
// C6: init(bytesNoCopy:length:deallocator:) on NSMutableData of 4 bytes: calls of the block on return, while alive, after the pool; the bytes.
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

/// What a deallocator block saw; kept by the probe.
private final class DeallocLog: @unchecked Sendable {
    var calls = 0
    var sameAddress = false
    var length = -1
}

func probe_Foundation_ValueClasses_c6_mutable_deallocator(_ r: Recorder) {
    let log = DeallocLog()
    let p = malloc(4)!
    let b = p.bindMemory(to: UInt8.self, capacity: 4)
    for i in 0..<4 { b[i] = UInt8(i + 1) }
    let address = Int(bitPattern: p)
    var callsOnReturn = -1
    var callsWhileAlive = -1
    autoreleasepool {
        let m = NSMutableData(bytesNoCopy: p, length: 4, deallocator: { q, len in
            log.calls += 1
            log.sameAddress = Int(bitPattern: q) == address
            log.length = len
            free(q)
        })
        callsOnReturn = log.calls
        r.record("bytes", bytes(m))
        m.append([5] as [UInt8], length: 1)
        callsWhileAlive = log.calls
        r.record("bytes_after_append", bytes(m))
    }
    r.record("calls_on_return", callsOnReturn)
    r.record("calls_while_alive", callsWhileAlive)
    r.record("calls_after", log.calls)
    r.record("same_address", log.sameAddress)
    r.record("block_length", log.length)
}
