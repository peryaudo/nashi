// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_Stride(_ r: Recorder) {
    let stride: Date.Stride.Type = TimeInterval.self
    _ = stride
    r.record("compiled", true)
}
