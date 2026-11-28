// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the result of the repeating schedule of ImmediateScheduler: whether it is an AnyCancellable, and cancel() once and twice (memo item I5).
import Combine
import ProbeKit

func probe_Combine_Schedulers_immediate_repeating_result(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    final class Log {
        var events: [String] = []
        func add(_ line: String) {
            events.append(line)
        }
    }
    let shared = ImmediateScheduler.shared
    var count = 0
    let cancellable = shared.schedule(after: shared.now, interval: .seconds(1), tolerance: .seconds(0), options: nil) {
        count += 1
    }
    r.record("is AnyCancellable", cancellable is AnyCancellable)
    r.record("count after call", count)
    cancellable.cancel()
    r.record("count after cancel", count)
    cancellable.cancel()
    r.record("count after second cancel", count)
}
