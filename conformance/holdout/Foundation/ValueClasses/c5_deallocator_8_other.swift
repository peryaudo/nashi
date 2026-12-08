// SPDX-License-Identifier: Apache-2.0
// C5: init(bytesNoCopy:length:deallocator:) on NSData of 3 bytes: calls of the block while alive and after the pool, its pointer and length.
import Foundation
import ProbeKit

/// What a deallocator block saw; kept by the probe.
private final class DeallocLog: @unchecked Sendable {
    var calls = 0
    var sameAddress = false
    var length = -1
}

func probe_Foundation_ValueClasses_c5_deallocator_8_other(_ r: Recorder) {
    let log = DeallocLog()
    let p = malloc(3)!
    let address = Int(bitPattern: p)
    var callsWhileAlive = -1
    autoreleasepool {
        let d = NSData(bytesNoCopy: p, length: 3, deallocator: { q, len in
            log.calls += 1
            log.sameAddress = Int(bitPattern: q) == address
            log.length = len
            free(q)
        })
        callsWhileAlive = log.calls
        r.record("length", d.length)
    }
    r.record("calls_while_alive", callsWhileAlive)
    r.record("calls_after", log.calls)
    r.record("same_address", log.sameAddress)
    r.record("block_length", log.length)
}
