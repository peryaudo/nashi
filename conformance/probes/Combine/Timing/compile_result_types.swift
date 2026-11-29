// SPDX-License-Identifier: Apache-2.0
// Compile probe: the result of each operator can be assigned to a variable of its type written out in full, and eraseToAnyPublisher() of each has the documented Output and Failure (memo item K3).
import Combine
import ProbeKit

func probe_Combine_Timing_compile_result_types(_ r: Recorder) {
    struct Failed: Error {}
    let up = PassthroughSubject<String, Failed>()
    let s = ImmediateScheduler.shared
    let a: Publishers.Debounce<PassthroughSubject<String, Failed>, ImmediateScheduler> = up.debounce(for: 1, scheduler: s)
    let b: Publishers.Throttle<PassthroughSubject<String, Failed>, ImmediateScheduler> = up.throttle(for: 1, scheduler: s, latest: true)
    let c: Publishers.Delay<PassthroughSubject<String, Failed>, ImmediateScheduler> = up.delay(for: 1, scheduler: s)
    let d: Publishers.Timeout<PassthroughSubject<String, Failed>, ImmediateScheduler> = up.timeout(1, scheduler: s)
    let e: Publishers.MeasureInterval<PassthroughSubject<String, Failed>, ImmediateScheduler> = up.measureInterval(using: s)
    let erased: [AnyPublisher<String, Failed>] = [a.eraseToAnyPublisher(), b.eraseToAnyPublisher(), c.eraseToAnyPublisher(), d.eraseToAnyPublisher()]
    let measured: AnyPublisher<ImmediateScheduler.SchedulerTimeType.Stride, Failed> = e.eraseToAnyPublisher()
    _ = (erased, measured)
    r.record("compiles", true)
}
