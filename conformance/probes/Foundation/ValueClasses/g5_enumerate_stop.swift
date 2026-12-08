// SPDX-License-Identifier: Apache-2.0
// G5: enumerateBytes(_:) on a mutable object built by three appends, the stop flag set in the first call: calls.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_g5_enumerate_stop(_ r: Recorder) {
    let d = NSMutableData()
    for k in 0..<3 { d.append([UInt8(k)] as [UInt8], length: 1) }

    var calls = 0
    var ranges: [[Int]] = []
    var seen: [Int] = []
    d.enumerateBytes { p, range, stop in
        calls += 1
        ranges.append([range.location, range.length])
        let b = p.assumingMemoryBound(to: UInt8.self)
        for i in 0..<range.length { seen.append(Int(b[i])) }
        stop.pointee = true
    }
    r.record("calls", calls)
    r.record("ranges", ranges)
    r.record("bytes", seen)
}
