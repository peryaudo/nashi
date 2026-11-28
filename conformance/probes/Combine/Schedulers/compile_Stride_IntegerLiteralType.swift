// SPDX-License-Identifier: Apache-2.0
// Compile probe: IntegerLiteralType of the stride is Int.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_Stride_IntegerLiteralType(_ r: Recorder) {
    func same<T>(_: T.Type, _: T.Type) {}
    same(ImmediateScheduler.SchedulerTimeType.Stride.IntegerLiteralType.self, Int.self)
    r.record("compiles", true)
}
