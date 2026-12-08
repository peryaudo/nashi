// SPDX-License-Identifier: Apache-2.0
// stride(from:to:by:) with a step of 0.1.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_stride_tenth_steps(_ r: Recorder) {
    let s = Array(stride(from: CGFloat(0), to: 1, by: 0.1))
    r.record("count", s.count)
    r.record("lastBits", s.last?.bitPattern)
    r.record("values", s.map { String(Double(bitPattern: UInt64($0.bitPattern))) })
}
