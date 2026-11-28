// SPDX-License-Identifier: Apache-2.0
// Compile probe: FloatLiteralType of the stride is Double.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_Stride_FloatLiteralType(_ r: Recorder) {
    func same<T>(_: T.Type, _: T.Type) {}
    same(ImmediateScheduler.SchedulerTimeType.Stride.FloatLiteralType.self, Double.self)
    r.record("compiles", true)
}
