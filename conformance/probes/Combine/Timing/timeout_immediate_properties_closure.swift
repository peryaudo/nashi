// SPDX-License-Identifier: Apache-2.0
// Ended the process, case B1: timeout over ImmediateScheduler.shared with a customError closure, built and read, nothing subscribed: building does not call the closure; the stored closure returns the error and raises the counter.
import Combine
import ProbeKit

func probe_Combine_Timing_timeout_immediate_properties_closure(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    final class Counter {
        var value = 0
    }
    let s = PassthroughSubject<Int, Oops>()
    let counter = Counter()
    let p = s.timeout(1, scheduler: ImmediateScheduler.shared, customError: { counter.value += 1; return .boom })
    r.record("closure calls after building", counter.value)
    r.record("upstream is the subject", p.upstream === s)
    r.record("interval magnitude", p.interval.magnitude)
    r.record("options is nil", p.options == nil)
    r.record("customError is nil", p.customError == nil)
    r.record("customError returns", p.customError.map { "\($0())" } ?? "no closure")
    r.record("closure calls after calling it", counter.value)
    withExtendedLifetime((s, p)) {}
}
