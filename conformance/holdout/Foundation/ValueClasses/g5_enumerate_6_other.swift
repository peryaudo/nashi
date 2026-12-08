// SPDX-License-Identifier: Apache-2.0
// G5: enumerateBytes(_:) on an NSData of 3 bytes: calls, ranges, bytes.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_g5_enumerate_6_other(_ r: Recorder) {
    let d = nsd([250, 0, 13])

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
