// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: minimumTolerance read twice, and from a copy of shared, gives equal strides (memo item I1).
import Combine
import ProbeKit

func probe_Combine_Schedulers_immediate_minimum_tolerance_twice(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    final class Log {
        var events: [String] = []
        func add(_ line: String) {
            events.append(line)
        }
    }
    let a = ImmediateScheduler.shared
    let b = a
    r.record("two reads equal", a.minimumTolerance == a.minimumTolerance)
    r.record("copy reads equal", a.minimumTolerance == b.minimumTolerance)
    r.record("magnitudes", [a.minimumTolerance.magnitude, b.minimumTolerance.magnitude])
}
