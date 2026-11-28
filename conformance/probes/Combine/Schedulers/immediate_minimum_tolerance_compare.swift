// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: minimumTolerance compared with Stride.zero, Stride(1), and Stride(-1) (memo item I1).
import Combine
import ProbeKit

func probe_Combine_Schedulers_immediate_minimum_tolerance_compare(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    final class Log {
        var events: [String] = []
        func add(_ line: String) {
            events.append(line)
        }
    }
    let tolerance = ImmediateScheduler.shared.minimumTolerance
    r.record("equals zero", tolerance == Stride.zero)
    r.record("less than positive", tolerance < Stride(1))
    r.record("greater than negative", tolerance > Stride(-1))
    r.record("equals seconds(0)", tolerance == Stride.seconds(0))
}
