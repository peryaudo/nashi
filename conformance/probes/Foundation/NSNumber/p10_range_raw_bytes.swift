// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_p10_range_raw_bytes(_ r: Recorder) {
    let v = NSValue(range: NSRange(location: 4, length: 10))
    var out = NSRange(location: 0, length: 0)
    withUnsafeMutableBytes(of: &out) { v.getValue($0.baseAddress!, size: $0.count) }
    r.record("size", MemoryLayout<NSRange>.size)
    r.record("location", out.location)
    r.record("length", out.length)
}
