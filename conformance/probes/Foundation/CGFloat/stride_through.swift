// SPDX-License-Identifier: Apache-2.0
// stride(from:through:by:) over CGFloat.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_stride_through(_ r: Recorder) {
    r.record("values", Array(stride(from: CGFloat(0), through: 1, by: 0.25)).map { String(Double(bitPattern: UInt64($0.bitPattern))) })
}
