// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the magnitude of minimumTolerance of ImmediateScheduler.shared (memo item I1).
import Combine
import ProbeKit

func probe_Combine_Schedulers_immediate_minimum_tolerance(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    final class Log {
        var events: [String] = []
        func add(_ line: String) {
            events.append(line)
        }
    }
    r.record("magnitude", ImmediateScheduler.shared.minimumTolerance.magnitude)
}
