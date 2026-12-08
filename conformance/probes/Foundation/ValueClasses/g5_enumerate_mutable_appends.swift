// SPDX-License-Identifier: Apache-2.0
// G5: enumerateBytes(_:) on a mutable object built by three appends, no stop: calls, ranges, bytes.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_g5_enumerate_mutable_appends(_ r: Recorder) {
    let d = NSMutableData()
    for k in 0..<3 { d.append([UInt8(k + 1)] as [UInt8], length: 1) }
    var calls = 0
    var ranges: [[Int]] = []
    var seen: [Int] = []
    d.enumerateBytes { p, range, stop in
        calls += 1
        ranges.append([range.location, range.length])
        let b = p.assumingMemoryBound(to: UInt8.self)
        for i in 0..<range.length { seen.append(Int(b[i])) }
        _ = stop
    }
    r.record("calls", calls)
    r.record("ranges", ranges)
    r.record("bytes", seen)
}
