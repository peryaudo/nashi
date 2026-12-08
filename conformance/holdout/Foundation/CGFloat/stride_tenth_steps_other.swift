// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_stride_tenth_steps_other(_ r: Recorder) {
    let s = Array(stride(from: CGFloat(0), to: 1, by: 0.3))
    r.record("count", s.count)
    r.record("values", s.map { String(Double(bitPattern: UInt64($0.bitPattern))) })
}
