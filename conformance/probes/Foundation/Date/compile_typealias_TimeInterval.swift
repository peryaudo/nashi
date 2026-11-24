// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_typealias_TimeInterval(_ r: Recorder) {
    let type: TimeInterval.Type = Double.self
    _ = type
    r.record("compiled", true)
}
