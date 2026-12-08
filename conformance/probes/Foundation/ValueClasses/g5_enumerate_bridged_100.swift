// SPDX-License-Identifier: Apache-2.0
// G5: enumerateBytes(_:) on a Data of 100 bytes bridged with as: calls and ranges.
import Foundation
import ProbeKit

/// The bytes 1 to n (modulo 256).
private func seq(_ n: Int) -> [UInt8] { (0..<n).map { UInt8(truncatingIfNeeded: $0 + 1) } }

func probe_Foundation_ValueClasses_g5_enumerate_bridged_100(_ r: Recorder) {
    let d = Data(seq(100)) as NSData
    var calls = 0
    var ranges: [[Int]] = []
    var sum = 0
    d.enumerateBytes { p, range, stop in
        calls += 1
        ranges.append([range.location, range.length])
        let b = p.assumingMemoryBound(to: UInt8.self)
        for i in 0..<range.length { sum += Int(b[i]) }
        _ = stop
    }
    r.record("calls", calls)
    r.record("ranges", ranges)
    r.record("sum", sum)
}
