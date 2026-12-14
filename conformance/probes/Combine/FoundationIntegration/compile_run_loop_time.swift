// SPDX-License-Identifier: Apache-2.0
// Spec memo RLT / OQT / DQT.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_compile_run_loop_time(_ r: Recorder) {
    func check(_ underlying: Date) {
        func conforms<T: Strideable & Codable & Hashable & Sendable>(_ time: T) {}
        var value = RunLoop.SchedulerTimeType(underlying)
        value.date = underlying
        let stride: RunLoop.SchedulerTimeType.Stride = value.distance(to: value)
        let later = value.advanced(by: stride)
        conforms(later)
        var hasher = Hasher()
        later.hash(into: &hasher)
        _ = (value < later, value == later)
    }
    _ = check
    r.record("compiles", true)
}
