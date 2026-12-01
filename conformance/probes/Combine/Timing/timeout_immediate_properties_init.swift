// SPDX-License-Identifier: Apache-2.0
// Ended the process, case B1: Publishers.Timeout(upstream:interval:scheduler:options:customError:) with ImmediateScheduler.shared and interval 1, built and read, nothing subscribed.
import Combine
import ProbeKit

func probe_Combine_Timing_timeout_immediate_properties_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    final class Counter {
        var value = 0
    }
    let s = PassthroughSubject<Int, Never>()
    let p = Publishers.Timeout(upstream: s, interval: 1, scheduler: ImmediateScheduler.shared, options: nil, customError: nil)
    r.record("upstream is the subject", p.upstream === s)
    r.record("interval magnitude", p.interval.magnitude)
    r.record("options is nil", p.options == nil)
    r.record("customError is nil", p.customError == nil)
    r.record("scheduler minimumTolerance magnitude", p.scheduler.minimumTolerance.magnitude)
    var ran = false
    p.scheduler.schedule { ran = true }
    r.record("scheduler schedule ran its action in the call", ran)
    withExtendedLifetime((s, p)) {}
}
