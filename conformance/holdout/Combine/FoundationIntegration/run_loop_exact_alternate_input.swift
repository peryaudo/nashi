// SPDX-License-Identifier: Apache-2.0
// Spec memo R6.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_run_loop_exact_alternate_input(_ r: Recorder) {
    typealias Stride = RunLoop.SchedulerTimeType.Stride
    r.record("small", Stride(exactly: 9)?.timeInterval)
    r.record("signed max", Stride(exactly: Int.max).map { String($0.timeInterval) })
    r.record("unsigned max", Stride(exactly: UInt64.max).map { String($0.timeInterval) })
    r.record("above exact double range", Stride(exactly: (Int64(1) << 53) + 1).map { String($0.timeInterval) })
}
