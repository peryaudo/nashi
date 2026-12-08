// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_stride_through_other(_ r: Recorder) {
    r.record("values", Array(stride(from: CGFloat(2), through: 1, by: -0.5)).map { String(Double(bitPattern: UInt64($0.bitPattern))) })
}
