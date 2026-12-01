// SPDX-License-Identifier: Apache-2.0
// Ended the process, case B1, boundary of the interval: timeout over ImmediateScheduler.shared with the interval 0 and with the floating-point literal 1.0, built and read, nothing subscribed.
import Combine
import ProbeKit

func probe_Combine_Timing_timeout_immediate_properties_boundary(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    final class Counter {
        var value = 0
    }
    let s = PassthroughSubject<Int, Never>()
    let zero = s.timeout(0, scheduler: ImmediateScheduler.shared)
    let float = s.timeout(1.0, scheduler: ImmediateScheduler.shared)
    r.record("zero interval magnitude", zero.interval.magnitude)
    r.record("float interval magnitude", float.interval.magnitude)
    r.record("zero upstream is the subject", zero.upstream === s)
    r.record("float upstream is the subject", float.upstream === s)
    r.record("zero options is nil", zero.options == nil)
    r.record("float customError is nil", float.customError == nil)
    withExtendedLifetime((s, zero, float)) {}
}
