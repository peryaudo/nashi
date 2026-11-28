// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: minimumTolerance compared with Stride.zero, Stride(25), and Stride(-25) (memo item I1).
// The public set observes the same behavior with other inputs in immediate_minimum_tolerance_compare.
import Combine
import ProbeKit

func probe_Combine_Schedulers_immediate_minimum_tolerance_compare_other(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    final class Log {
        var events: [String] = []
        func add(_ line: String) {
            events.append(line)
        }
    }
    let tolerance = ImmediateScheduler.shared.minimumTolerance
    r.record("equals zero", tolerance == Stride.zero)
    r.record("less than positive", tolerance < Stride(25))
    r.record("greater than negative", tolerance > Stride(-25))
    r.record("equals seconds(0)", tolerance == Stride.seconds(0))
}
