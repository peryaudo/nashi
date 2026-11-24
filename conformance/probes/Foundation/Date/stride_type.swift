// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_stride_type(_ r: Recorder) {
    r.record("strideIsDouble", Date.Stride.self == Double.self)
    r.record("strideIsTimeInterval", Date.Stride.self == TimeInterval.self)
}
