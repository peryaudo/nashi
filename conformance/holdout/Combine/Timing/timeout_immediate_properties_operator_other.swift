// SPDX-License-Identifier: Apache-2.0
// Ended the process, case B1: subject.timeout(3, scheduler: ImmediateScheduler.shared) built through the operator and read, nothing subscribed: upstream, interval, options, customError, and the scheduler by use.
// The public set observes the same behavior with other inputs in timeout_immediate_properties_operator.
import Combine
import ProbeKit

func probe_Combine_Timing_timeout_immediate_properties_operator_other(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    final class Counter {
        var value = 0
    }
    let s = PassthroughSubject<Int, Never>()
    let p = s.timeout(3, scheduler: ImmediateScheduler.shared)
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
