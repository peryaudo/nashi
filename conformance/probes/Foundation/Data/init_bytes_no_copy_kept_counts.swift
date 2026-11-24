// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: from which count on the given memory is kept. For each count
// from 1 to 32, whether the custom deallocator has not yet run while the value is alive.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_no_copy_kept_counts(_ r: Recorder) {
    final class Log { var calls = 0 }
    var keptCounts: [Int] = []
    for n in 1...32 {
        let log = Log()
        let p = UnsafeMutableRawPointer.allocate(byteCount: n, alignment: 1)
        p.initializeMemory(as: UInt8.self, repeating: 1, count: n)
        do {
            let d = Data(bytesNoCopy: p, count: n, deallocator: .custom({ _, _ in log.calls += 1 }))
            let calls = withExtendedLifetime(d) { log.calls }
            if calls == 0 { keptCounts.append(n) }
        }
        p.deallocate()
    }
    r.record("keptCounts", keptCounts)
}
