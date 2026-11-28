// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: Stride(exactly:) called through a function generic over BinaryInteger and through Numeric (memo item S5).
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_init_exactly_generic(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    func make<T: BinaryInteger>(_ value: T) -> Stride? {
        return Stride(exactly: value)
    }
    func numeric<N: Numeric, T: BinaryInteger>(_: N.Type, _ value: T) -> N? {
        return N(exactly: value)
    }
    r.record("UInt16 magnitude", make(UInt16(300))?.magnitude ?? 0)
    r.record("Int32 magnitude", make(Int32(-300))?.magnitude ?? 0)
    r.record("through Numeric magnitude", numeric(Stride.self, Int16(300))?.magnitude ?? 0)
    r.record("UInt64.max through Numeric is nil", numeric(Stride.self, UInt64.max) == nil)
}
