// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.MeasureInterval is a Publisher whose Output is the scheduler's stride and whose Failure is the upstream's, and receive(subscriber:) takes a subscriber of them.
import Combine
import ProbeKit

func probe_Combine_Timing_compile_conformances_MeasureInterval(_ r: Recorder) {
    struct Failed: Error {}
    typealias Tested = Publishers.MeasureInterval<PassthroughSubject<String, Failed>, ImmediateScheduler>
    func need<T: Publisher>(_: T.Type) where T.Output == ImmediateScheduler.SchedulerTimeType.Stride, T.Failure == Failed {}
    need(Tested.self)
    let output: Tested.Output.Type = ImmediateScheduler.SchedulerTimeType.Stride.self
    let failure: Tested.Failure.Type = Failed.self
    func attach<S: Subscriber>(_ publisher: Tested, _ subscriber: S) where S.Input == ImmediateScheduler.SchedulerTimeType.Stride, S.Failure == Failed {
        publisher.receive(subscriber: subscriber)
    }
    _ = attach(_:_:) as (Tested, AnySubscriber<ImmediateScheduler.SchedulerTimeType.Stride, Failed>) -> Void
    _ = (output, failure)
    r.record("compiles", true)
}
